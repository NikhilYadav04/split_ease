/**
 * DebtSimplifier — Greedy Min-Cash-Flow algorithm.
 * Minimizes the number of transactions needed to settle all debts.
 *
 * @param {Array<{userId: string, name: string, net: number}>} balances
 * @returns {Array<{fromUserId, fromName, toUserId, toName, amount}>}
 */
function simplify(balances) {
    const creditors = [];
    const debtors = [];

    balances.forEach((b) => {
        if (b.net > 0.01) creditors.push({ ...b });
        else if (b.net < -0.01) debtors.push({ ...b });
    });

    const settlements = [];

    while (creditors.length > 0 && debtors.length > 0) {
        // Sort descending so largest amounts are processed first
        creditors.sort((a, b) => b.net - a.net);
        debtors.sort((a, b) => a.net - b.net); // most negative first

        const creditor = creditors[0];
        const debtor = debtors[0];

        const transfer = +Math.min(creditor.net, Math.abs(debtor.net)).toFixed(2);

        settlements.push({
            fromUserId: debtor.userId,
            fromName: debtor.name,
            toUserId: creditor.userId,
            toName: creditor.name,
            amount: transfer,
        });

        creditor.net = +(creditor.net - transfer).toFixed(2);
        debtor.net = +(debtor.net + transfer).toFixed(2);

        if (Math.abs(creditor.net) <= 0.01) creditors.shift();
        if (Math.abs(debtor.net) <= 0.01) debtors.shift();
    }

    return settlements;
}

module.exports = { simplify };
