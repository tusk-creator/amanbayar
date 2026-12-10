// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title AmanBayar — milestone escrow for freelance invoices on Aevum
/// @notice Client locks tUSD8 per milestone. The freelancer can see the locked
///         balance on-chain BEFORE starting work ("lihat dulu, kerja kemudian").
///         Client releases a milestone on acceptance; if the client disappears,
///         the freelancer claims it after its deadline; if they disagree, a
///         mutually-chosen arbitrator decides. The arbitrator can only pick a
///         side — it can never take the funds (except the optional arbitrator
///         fee agreed at creation, paid from the disputed milestone only).
/// @dev Kwitansi Kerja (putaran 4): every milestone paid to the freelancer
///      writes an on-chain work receipt (event WorkReceipt + counters in
///      workHistory) — the escrow becomes a machine that builds the
///      freelancer's portable reputation, checkable by the next client
///      before locking funds.
/// @dev Putaran 5: receipts have a minimum — only milestones >=
///      MIN_RECEIPT_AMOUNT (10 tUSD8) write a receipt, so pumping the
///      `completed` counter with dust escrows costs real money per receipt,
///      and `totalPaid` is a value-weighted signal, not a raw count.
/// @dev Putaran 6: milestones themselves have a minimum —
///      MIN_MILESTONE_AMOUNT (1 tUSD8) in `createEscrow`, so dust
///      milestones cannot be created at all (anti-spam storage/event);
///      and the arbitrator must explicitly `acceptArbitration` before any
///      dispute can be raised or resolved — a dispute is never assigned
///      to an arbitrator who never responded (complements the putaran 5
///      dispute timeout, which only helps AFTER a dispute exists).
/// @dev Aevum testnet is Shanghai EVM: no Cancun opcodes, no transient storage.
///      Minimal dependencies on purpose: only a tiny IERC20 interface, no
///      external libraries, so the contract is auditable in one file.
///      Transfers use a SafeERC20-style low-level helper (no library): tokens
///      that return no bool (old USDT style) still work, and fee-on-transfer
///      tokens are rejected at funding time because the received amount is
///      measured on-chain.
///      Anti-rug-pull (putaran 3): once the freelancer accepts the escrow,
///      the client can no longer cancel it unilaterally — cancellation then
///      needs the freelancer's approval. Cancel is partial: only milestones
///      still Locked are refunded, never an all-or-nothing lock-up.
interface IERC20 {
    function approve(address spender, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @dev Putaran 7: freelancer dan arbiter tidak boleh alamat kontrak itu
///      sendiri — payout ke `address(this)` terkunci selamanya (tidak ada
///      fallback/sweep di kontrak), dan arbiter yang adalah kontrak tidak
///      bisa memanggil `resolveDispute`. Satu `require` yang sama menutup
///      keduanya (temuan LOW probe penulis R5 §3.1 + §3.3). Token =
///      `address(this)` TIDAK perlu dicek: call transfer ke kontrak tanpa
///      fallback gagal → `createEscrow` revert dengan sendirinya.
contract AmanBayar {
    enum MilestoneState {
        Locked, // funded, waiting
        Released, // paid to freelancer
        Refunded, // returned to client (dispute lost by freelancer / cancelled)
        Disputed // waiting for arbitrator
    }

    struct Milestone {
        uint256 amount;
        uint256 deadline; // unix time; freelancer may claim after this if still Locked
        MilestoneState state;
        uint256 disputeRaisedAt; // 0 = never disputed; block.timestamp of raiseDispute
    }

    struct Escrow {
        address client;
        address freelancer;
        address arbitrator;
        address token;
        uint256 totalLocked; // still held by the contract for this escrow
        bool cancelled;
        bool freelancerAccepted; // freelancer saw the locked funds and accepted the job
        bool arbitratorAccepted; // arbitrator explicitly accepted the role (putaran 6)
        bool cancelApproved; // freelancer approved a mutual cancellation
        uint256 arbitratorFeeBps; // optional fee on disputed milestones, 0..1000 (max 10%)
    }

    uint256 public nextEscrowId;
    mapping(uint256 => Escrow) public escrows;
    mapping(uint256 => Milestone[]) public milestones;

    /// @dev Kwitansi Kerja counters per freelancer — only the contract itself
    ///      can write them, and only when funds actually move (see _recordReceipt).
    struct ReceiptStats {
        uint256 completed; // milestones paid to this freelancer
        uint256 totalPaid; // total tUSD8 (smallest units) paid to this freelancer
        uint256 onTimeCount; // of those, paid on/before the milestone deadline
        uint256 disputeCount; // of those, disputed at least once before payment
    }
    mapping(address => ReceiptStats) public workStats;

    event EscrowCreated(
        uint256 indexed escrowId,
        address indexed client,
        address indexed freelancer,
        address arbitrator,
        address token,
        uint256 totalAmount,
        uint256 arbitratorFeeBps
    );
    event EscrowAccepted(uint256 indexed escrowId, address indexed freelancer);
    event ArbitrationAccepted(uint256 indexed escrowId, address indexed arbitrator);
    event CancelApproved(uint256 indexed escrowId, address indexed freelancer);
    event MilestoneReleased(uint256 indexed escrowId, uint256 indexed index, address indexed freelancer, uint256 amount);
    event MilestoneClaimed(uint256 indexed escrowId, uint256 indexed index, address indexed freelancer, uint256 amount);
    event DisputeRaised(uint256 indexed escrowId, uint256 indexed index, address indexed by);
    event DisputeTimedOut(
        uint256 indexed escrowId, uint256 indexed index, address indexed freelancer, uint256 amount
    );
    event DisputeResolved(
        uint256 indexed escrowId, uint256 indexed index, address indexed arbitrator, bool paidFreelancer, uint256 amount
    );
    event ArbitratorFeePaid(uint256 indexed escrowId, uint256 indexed index, address indexed arbitrator, uint256 fee);
    event EscrowCancelled(uint256 indexed escrowId, address indexed client, uint256 refunded);
    event WorkReceipt(
        uint256 indexed escrowId,
        uint256 indexed index,
        address indexed freelancer,
        address client,
        uint256 amount,
        bool onTime,
        bool disputed
    );

    // Minimal reentrancy guard (no external libs).
    uint256 private _locked = 1;

    /// @dev Kwitansi Kerja minimum (putaran 5, temuan Hermes R4 3.1): hanya
    ///      milestone >= 10 tUSD8 yang menulis kwitansi. Tanpa ambang,
    ///      penyerang bisa memompa `completed` dengan escrow debu 1 unit
    ///      (modal hampir nol, hanya gas). Dana debu tetap dibayar normal —
    ///      hanya kwitansinya yang tidak dicatat.
    uint256 public constant MIN_RECEIPT_AMOUNT = 10_000000; // 10 tUSD8 (6 decimals)

    /// @dev Minimum milestone (putaran 6, rekomendasi Hermes R5 #2): tiap
    ///      milestone harus >= 1 tUSD8. Tanpa ambang, kontrak bisa di-spam
    ///      20 milestone debu (1 unit) yang mengotori storage + event dan
    ///      mengaburkan Kwitansi Kerja — ambang kwitansi putaran 5 (10 tUSD8)
    ///      hanya menahan reputasi, bukan spam milestone itu sendiri.
    ///      Ambang 1 tUSD8 (bukan 10) supaya escrow kecil yang sah tetap bisa
    ///      dibuat: milestone 1-9 tUSD8 dibayar normal, hanya kwitansinya
    ///      yang tidak tercatat (tetap di bawah MIN_RECEIPT_AMOUNT).
    uint256 public constant MIN_MILESTONE_AMOUNT = 1_000000; // 1 tUSD8 (6 decimals)

    /// @dev Batas waktu putusan arbiter (putaran 5, temuan Hermes R4 3.2):
    ///      kalau arbiter tidak memutus dalam 14 hari sejak sengketa dibuka
    ///      DAN deadline milestone sudah lewat, freelancer bisa mengklaim
    ///      lewat `claimDisputeTimeout` — dana tidak stuck selamanya karena
    ///      arbiter menghilang. Arbiter selalu mendapat minimal 14 hari.
    uint256 public constant DISPUTE_TIMEOUT = 14 days;

    modifier nonReentrant() {
        require(_locked == 1, "AmanBayar: reentrant call");
        _locked = 2;
        _;
        _locked = 1;
    }

    modifier escrowExists(uint256 escrowId) {
        require(escrowId < nextEscrowId, "AmanBayar: escrow does not exist");
        _;
    }

    modifier notCancelled(uint256 escrowId) {
        require(!escrows[escrowId].cancelled, "AmanBayar: escrow cancelled");
        _;
    }

    /// @notice SafeERC20-style transfer: accepts tokens that return no bool
    ///         (old USDT style) and reverts only when the call fails or
    ///         returns false.
    function _safeTransfer(address token, address to, uint256 amount) internal {
        (bool ok, bytes memory data) = token.call(abi.encodeWithSelector(IERC20.transfer.selector, to, amount));
        require(ok && (data.length == 0 || abi.decode(data, (bool))), "AmanBayar: transfer failed");
    }

    function _safeTransferFrom(address token, address from, address to, uint256 amount) internal {
        (bool ok, bytes memory data) =
            token.call(abi.encodeWithSelector(IERC20.transferFrom.selector, from, to, amount));
        require(ok && (data.length == 0 || abi.decode(data, (bool))), "AmanBayar: transferFrom failed");
    }

    /// @notice Create an escrow and fund it in one call. Caller must approve
    ///         `totalAmount` of `token` to this contract first.
    /// @param freelancer Who does the work and gets paid.
    /// @param arbitrator Chosen by both sides at creation; only picks a side.
    /// @param token ERC-20 used for payment (tUSD8 on Aevum testnet).
    /// @param amounts tUSD8 per milestone, in smallest units (6 decimals).
    /// @param deadlines Unix deadline per milestone; must be in the future.
    /// @param arbitratorFeeBps Optional arbitrator fee on disputed milestones,
    ///        in basis points (0 = none, max 1000 = 10%). Paid from the
    ///        disputed milestone when the arbitrator resolves it.
    function createEscrow(
        address freelancer,
        address arbitrator,
        address token,
        uint256[] calldata amounts,
        uint256[] calldata deadlines,
        uint256 arbitratorFeeBps
    ) external nonReentrant returns (uint256 escrowId) {
        require(freelancer != address(0), "AmanBayar: freelancer zero");
        require(arbitrator != address(0), "AmanBayar: arbitrator zero");
        require(token != address(0), "AmanBayar: token zero");
        // Neutrality: the arbitrator must be a third party — a client who is
        // also the arbitrator could resolve every dispute in their own favour,
        // and a freelancer cannot escrow with themselves.
        require(freelancer != msg.sender, "AmanBayar: freelancer is client");
        require(arbitrator != msg.sender, "AmanBayar: arbitrator is client");
        require(arbitrator != freelancer, "AmanBayar: arbitrator is freelancer");
        // Putaran 7 (temuan LOW probe penulis R5 §3.1 + §3.3): freelancer
        // atau arbiter yang adalah alamat kontrak ini sendiri — payout ke
        // kontrak terkunci selamanya (tidak ada sweep), dan arbiter-kontrak
        // tidak bisa memutus sengketa. Ini kesalahan isi alamat oleh klien,
        // bukan serangan luar — tapi satu require murah menutupnya.
        require(freelancer != address(this), "AmanBayar: freelancer is contract");
        require(arbitrator != address(this), "AmanBayar: arbitrator is contract");
        require(amounts.length > 0, "AmanBayar: no milestones");
        require(amounts.length == deadlines.length, "AmanBayar: length mismatch");
        require(amounts.length <= 20, "AmanBayar: too many milestones");
        require(arbitratorFeeBps <= 1000, "AmanBayar: fee too high");

        uint256 total;
        for (uint256 i = 0; i < amounts.length; i++) {
            require(amounts[i] > 0, "AmanBayar: zero milestone");
            require(amounts[i] >= MIN_MILESTONE_AMOUNT, "AmanBayar: milestone below minimum");
            require(deadlines[i] > block.timestamp, "AmanBayar: deadline in past");
            total += amounts[i];
        }

        escrowId = nextEscrowId++;
        Escrow storage e = escrows[escrowId];
        e.client = msg.sender;
        e.freelancer = freelancer;
        e.arbitrator = arbitrator;
        e.token = token;
        e.totalLocked = total;
        e.arbitratorFeeBps = arbitratorFeeBps;

        for (uint256 i = 0; i < amounts.length; i++) {
            milestones[escrowId].push(
                Milestone({amount: amounts[i], deadline: deadlines[i], state: MilestoneState.Locked, disputeRaisedAt: 0})
            );
        }

        // Fee-on-transfer guard: measure what actually arrived. A token that
        // takes a fee on transfer would leave the contract underfunded and
        // the last payout/refund would fail — reject it up front instead.
        uint256 before = IERC20(token).balanceOf(address(this));
        _safeTransferFrom(token, msg.sender, address(this), total);
        uint256 received = IERC20(token).balanceOf(address(this)) - before;
        require(received >= total, "AmanBayar: fee-on-transfer token");
        emit EscrowCreated(escrowId, msg.sender, freelancer, arbitrator, token, total, arbitratorFeeBps);
    }

    /// @notice Freelancer accepts the job after seeing the locked funds
    ///         on-chain. After acceptance the client can no longer cancel
    ///         unilaterally — cancellation then needs `approveCancel`.
    ///         This is what makes "lihat dulu, kerja kemudian" a guarantee,
    ///         not just a view.
    function freelancerAccept(uint256 escrowId) external escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.freelancer, "AmanBayar: only freelancer");
        require(!e.freelancerAccepted, "AmanBayar: already accepted");
        e.freelancerAccepted = true;
        emit EscrowAccepted(escrowId, msg.sender);
    }

    /// @notice Arbitrator explicitly accepts the role (putaran 6, rekomendasi
    ///         Hermes R5 #3). Before this, the arbitrator was appointed
    ///         without consent: a dispute could be assigned to someone who
    ///         never responds, and the only remedy was the putaran 5
    ///         dispute timeout — 14 days + deadline of waiting. Accepting
    ///         up front proves the arbitrator is aware and reachable
    ///         BEFORE the freelancer starts work, so deadlocks are
    ///         prevented at the source instead of recovered from.
    ///         Until accepted, no dispute can be raised and the arbitrator
    ///         cannot be paid any fee (see `raiseDispute` /
    ///         `resolveDispute`); release / claim / cancel are unaffected —
    ///         the escrow still works, only arbitration is locked.
    ///         Accepting is free and one-way: there is no "unaccept", the
    ///         same as `freelancerAccept`. If the appointed arbitrator
    ///         never accepts, the parties create a new escrow with a
    ///         responsive arbitrator (the client can still cancel the
    ///         untouched escrow and refund).
    function acceptArbitration(uint256 escrowId) external escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.arbitrator, "AmanBayar: only arbitrator");
        require(!e.arbitratorAccepted, "AmanBayar: already accepted");
        e.arbitratorAccepted = true;
        emit ArbitrationAccepted(escrowId, msg.sender);
    }

    /// @notice Freelancer approves a mutual cancellation after acceptance.
    ///         Without this, `cancelEscrow` reverts once the escrow is accepted.
    function approveCancel(uint256 escrowId) external escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.freelancer, "AmanBayar: only freelancer");
        require(e.freelancerAccepted, "AmanBayar: not accepted yet");
        e.cancelApproved = true;
        emit CancelApproved(escrowId, msg.sender);
    }

    /// @notice Client accepts the work and releases one milestone to the freelancer.
    function releaseMilestone(uint256 escrowId, uint256 index) external nonReentrant escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.client, "AmanBayar: only client");
        Milestone storage m = _milestone(escrowId, index);
        require(m.state == MilestoneState.Locked, "AmanBayar: not locked");
        m.state = MilestoneState.Released;
        e.totalLocked -= m.amount;
        _safeTransfer(e.token, e.freelancer, m.amount);
        _recordReceipt(escrowId, index, m.amount);
        emit MilestoneReleased(escrowId, index, e.freelancer, m.amount);
    }

    /// @notice Freelancer claims a milestone whose deadline passed without
    ///         release — the "client disappeared" path. No client signature
    ///         needed after the deadline.
    /// @dev A dispute opened AFTER the deadline cannot block the claim: the
    ///      client cannot front-run `claimExpired` with a late `raiseDispute`.
    ///      A dispute opened BEFORE the deadline still blocks it (state
    ///      Disputed + disputeRaisedAt <= deadline) and must be resolved by
    ///      the arbitrator — or by `claimDisputeTimeout` once the timeout passes.
    function claimExpired(uint256 escrowId, uint256 index) external nonReentrant escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.freelancer, "AmanBayar: only freelancer");
        Milestone storage m = _milestone(escrowId, index);
        bool claimable = m.state == MilestoneState.Locked
            || (m.state == MilestoneState.Disputed && m.disputeRaisedAt > m.deadline);
        require(claimable, "AmanBayar: not locked");
        require(block.timestamp > m.deadline, "AmanBayar: deadline not passed");
        m.state = MilestoneState.Released;
        e.totalLocked -= m.amount;
        _safeTransfer(e.token, e.freelancer, m.amount);
        _recordReceipt(escrowId, index, m.amount);
        emit MilestoneClaimed(escrowId, index, e.freelancer, m.amount);
    }

    /// @notice Freelancer claims a milestone whose dispute the arbitrator
    ///         never resolved — the "arbitrator disappeared" path (putaran 5,
    ///         temuan Hermes R4 3.2). Requires BOTH: the milestone deadline
    ///         has passed AND at least DISPUTE_TIMEOUT (14 days) has passed
    ///         since the dispute was raised, so the arbitrator always gets
    ///         at least 14 days to decide.
    /// @dev Why the freelancer (not a refund to the client): the dispute
    ///      itself presumes work was delivered and contested; the contract's
    ///      default for a missing counterparty is to pay the worker
    ///      (`claimExpired`); and a refund-on-timeout would let a client
    ///      grief the freelancer by appointing a non-responsive arbitrator.
    ///      No arbitrator fee is taken — the arbitrator did no work.
    ///      After this claim the milestone is Released, so `resolveDispute`
    ///      can no longer reverse it.
    function claimDisputeTimeout(uint256 escrowId, uint256 index)
        external
        nonReentrant
        escrowExists(escrowId)
        notCancelled(escrowId)
    {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.freelancer, "AmanBayar: only freelancer");
        Milestone storage m = _milestone(escrowId, index);
        require(m.state == MilestoneState.Disputed, "AmanBayar: not disputed");
        require(block.timestamp > m.deadline, "AmanBayar: deadline not passed");
        require(
            block.timestamp >= m.disputeRaisedAt + DISPUTE_TIMEOUT, "AmanBayar: dispute timeout not reached"
        );
        m.state = MilestoneState.Released;
        e.totalLocked -= m.amount;
        _safeTransfer(e.token, e.freelancer, m.amount);
        _recordReceipt(escrowId, index, m.amount);
        emit DisputeTimedOut(escrowId, index, e.freelancer, m.amount);
    }

    /// @notice Client or freelancer opens a dispute on a locked milestone.
    /// @dev Putaran 6: the arbitrator must have accepted first
    ///      (`acceptArbitration`) — a dispute cannot be opened against an
    ///      arbitrator who never agreed to the role.
    function raiseDispute(uint256 escrowId, uint256 index) external nonReentrant escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.client || msg.sender == e.freelancer, "AmanBayar: only parties");
        require(e.arbitratorAccepted, "AmanBayar: arbitrator not accepted");
        Milestone storage m = _milestone(escrowId, index);
        require(m.state == MilestoneState.Locked, "AmanBayar: not locked");
        m.state = MilestoneState.Disputed;
        m.disputeRaisedAt = block.timestamp;
        emit DisputeRaised(escrowId, index, msg.sender);
    }

    /// @notice Arbitrator resolves a dispute: pay the freelancer or refund the
    ///         client. The arbitrator can NEVER receive the funds itself,
    ///         except the optional fee agreed at creation, paid from the
    ///         disputed milestone only.
    /// @dev Putaran 6: acceptance is checked here too (defense in depth) —
    ///      no fee can ever be paid to an arbitrator who never accepted,
    ///      even if a dispute somehow existed before acceptance.
    function resolveDispute(uint256 escrowId, uint256 index, bool payFreelancer) external nonReentrant escrowExists(escrowId) notCancelled(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.arbitrator, "AmanBayar: only arbitrator");
        require(e.arbitratorAccepted, "AmanBayar: arbitrator not accepted");
        Milestone storage m = _milestone(escrowId, index);
        require(m.state == MilestoneState.Disputed, "AmanBayar: not disputed");
        e.totalLocked -= m.amount;
        uint256 fee = _arbitratorFee(m.amount, e.arbitratorFeeBps);
        uint256 payout = m.amount - fee;
        if (payFreelancer) {
            m.state = MilestoneState.Released;
            _safeTransfer(e.token, e.freelancer, payout);
            _recordReceipt(escrowId, index, payout);
        } else {
            m.state = MilestoneState.Refunded;
            _safeTransfer(e.token, e.client, payout);
        }
        if (fee > 0) {
            _safeTransfer(e.token, e.arbitrator, fee);
            emit ArbitratorFeePaid(escrowId, index, msg.sender, fee);
        }
        emit DisputeResolved(escrowId, index, msg.sender, payFreelancer, m.amount);
    }

    /// @notice Client cancels an escrow and gets back ONLY the milestones
    ///         that are still Locked. Released milestones stay paid; disputed
    ///         milestones stay with the arbitrator. Before the freelancer
    ///         accepts, the client may cancel alone; after acceptance, the
    ///         freelancer must approve (`approveCancel`) first.
    /// @dev The escrow is marked cancelled only when nothing is left to
    ///      decide — i.e. no milestone is still Disputed. Otherwise it stays
    ///      active so the arbitrator can still resolve the open dispute.
    function cancelEscrow(uint256 escrowId) external nonReentrant escrowExists(escrowId) {
        Escrow storage e = escrows[escrowId];
        require(msg.sender == e.client, "AmanBayar: only client");
        require(!e.cancelled, "AmanBayar: already cancelled");
        if (e.freelancerAccepted) {
            require(e.cancelApproved, "AmanBayar: cancel needs freelancer approval");
        }
        uint256 n = milestones[escrowId].length;
        uint256 refund;
        bool hasDisputed;
        for (uint256 i = 0; i < n; i++) {
            Milestone storage m = milestones[escrowId][i];
            if (m.state == MilestoneState.Locked) {
                refund += m.amount;
                m.state = MilestoneState.Refunded;
            } else if (m.state == MilestoneState.Disputed) {
                hasDisputed = true;
            }
        }
        require(refund > 0, "AmanBayar: nothing locked to refund");
        e.totalLocked -= refund;
        if (!hasDisputed) {
            e.cancelled = true;
        }
        _safeTransfer(e.token, e.client, refund);
        emit EscrowCancelled(escrowId, msg.sender, refund);
    }

    // ---- views ----

    function milestoneCount(uint256 escrowId) external view escrowExists(escrowId) returns (uint256) {
        return milestones[escrowId].length;
    }

    function getMilestone(uint256 escrowId, uint256 index)
        external
        view
        escrowExists(escrowId)
        returns (uint256 amount, uint256 deadline, MilestoneState state)
    {
        Milestone storage m = _milestone(escrowId, index);
        return (m.amount, m.deadline, m.state);
    }

    function escrowBalance(uint256 escrowId) external view escrowExists(escrowId) returns (uint256) {
        return escrows[escrowId].totalLocked;
    }

    /// @notice Kwitansi Kerja — portable work history of a freelancer, built
    ///         only from receipts the contract itself wrote when funds moved.
    /// @dev Putaran 5: the counters only count receipts — milestones >=
    ///      MIN_RECEIPT_AMOUNT. `totalPaid` is the sum of receipted payouts
    ///      (value-weighted reputation), not of every transfer; dust
    ///      payments (< 10 tUSD8) still pay out normally but write no receipt.
    function workHistory(address freelancer)
        external
        view
        returns (uint256 completed, uint256 totalPaid, uint256 onTimeCount, uint256 disputeCount)
    {
        ReceiptStats storage s = workStats[freelancer];
        return (s.completed, s.totalPaid, s.onTimeCount, s.disputeCount);
    }

    /// @notice Rata-rata nilai per Kwitansi Kerja (putaran 5) — sinyal
    ///         berbobot nilai untuk panel reputasi. 0 kalau belum ada kwitansi.
    ///         Klien yang teliti membandingkan angka ini dengan `completed`:
    ///         2.000 kwitansi dengan rata-rata 10 tUSD8 berbobot jauh lebih
    ///         kecil dari 20 kwitansi dengan rata-rata 500 tUSD8.
    function avgReceiptValue(address freelancer) external view returns (uint256) {
        ReceiptStats storage s = workStats[freelancer];
        if (s.completed == 0) return 0;
        return s.totalPaid / s.completed;
    }

    /// @notice Write one Kwitansi Kerja for a milestone just paid to the freelancer.
    /// @dev onTime means the funds settled on/before the milestone deadline.
    ///      A post-deadline claim (claimExpired) is therefore always
    ///      onTime = false — the delay is the client's disappearance, not the
    ///      freelancer's fault; the receipt records the fact, it does not
    ///      blame the freelancer (disputed is tracked separately).
    ///      No receipt is ever written on a refund to the client.
    ///      Putaran 5: no receipt for dust milestones — only `m.amount >=
    ///      MIN_RECEIPT_AMOUNT` is recorded. The threshold is on the
    ///      milestone value (the economic weight of the job); the receipt
    ///      records the amount actually paid, which for a resolved dispute
    ///      is the payout after the arbitrator fee.
    function _recordReceipt(uint256 escrowId, uint256 index, uint256 amount) internal {
        Escrow storage e = escrows[escrowId];
        Milestone storage m = milestones[escrowId][index];
        if (m.amount < MIN_RECEIPT_AMOUNT) return; // debu: dibayar, tapi tanpa kwitansi
        bool onTime = block.timestamp <= m.deadline;
        bool disputed = m.disputeRaisedAt != 0;
        ReceiptStats storage s = workStats[e.freelancer];
        s.completed += 1;
        s.totalPaid += amount;
        if (onTime) s.onTimeCount += 1;
        if (disputed) s.disputeCount += 1;
        emit WorkReceipt(escrowId, index, e.freelancer, e.client, amount, onTime, disputed);
    }

    /// @notice Fee arbiter dengan pembulatan KE ATAS (putaran 5, temuan
    ///         Hermes R4 3.3): pembagian bulat ke bawah membuat fee 0 pada
    ///         milestone kecil (500 unit @ 10 bps = 5000/10000 = 0), jadi
    ///         arbiter tidak punya insentif memutus sengketa kecil.
    ///         Pembulatan ke atas menjamin fee >= 1 unit terkecil kapan pun
    ///         feeBps > 0 dan amount > 0; fee tetap 0 kalau feeBps == 0
    ///         ((0 + 9999) / 10000 == 0), dan fee yang sudah bulat tidak
    ///         berubah. Kelebihan maksimalnya < 1 unit per putusan — biaya
    ///         yang wajar untuk insentif arbiter. Catatan jujur: pada
    ///         milestone debu (mis. 1 unit @ 10%) fee yang dibulatkan ke atas
    ///         bisa memakan seluruh milestone — satu alasan lagi memakai
    ///         milestone >= 10 tUSD8 (lihat MIN_RECEIPT_AMOUNT).
    function _arbitratorFee(uint256 amount, uint256 bps) internal pure returns (uint256) {
        return (amount * bps + 9999) / 10000;
    }

    function _milestone(uint256 escrowId, uint256 index) internal view returns (Milestone storage) {
        require(index < milestones[escrowId].length, "AmanBayar: milestone out of range");
        return milestones[escrowId][index];
    }
}
