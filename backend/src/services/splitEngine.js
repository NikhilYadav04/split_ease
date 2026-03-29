/**
 * SplitEngine — calculates per-member split amounts for an expense.
 *
 * @param {object} params
 * @param {number} params.amount        - Total expense amount
 * @param {'EQUAL'|'CUSTOM'} params.splitType
 * @param {Array<{userId: string, customAmount?: number}>} params.participants
 * @returns {Array<{userId: string, amount: number}>}
 */
function calculate({ amount, splitType, participants }) {
    if (!participants || participants.length === 0) {
        throw new Error('At least one participant required');
    }

    if (splitType === 'EQUAL') {
        const share = +(amount / participants.length).toFixed(2);
        // Distribute rounding remainder to first participant
        const total = share * participants.length;
        const remainder = +(amount - total).toFixed(2);

        return participants.map((p, i) => ({
            userId: p.userId,
            amount: i === 0 ? +(share + remainder).toFixed(2) : share,
        }));
    }

    if (splitType === 'CUSTOM') {
        const customAmounts = participants.map((p) => p.customAmount || 0);
        const sum = +customAmounts.reduce((acc, v) => acc + v, 0).toFixed(2);

        if (Math.abs(sum - amount) > 0.01) {
            throw new Error(`Custom split amounts (${sum}) must equal total (${amount})`);
        }

        return participants.map((p) => ({
            userId: p.userId,
            amount: +(p.customAmount || 0).toFixed(2),
        }));
    }

    throw new Error(`Unsupported split type: ${splitType}`);
}

module.exports = { calculate };
