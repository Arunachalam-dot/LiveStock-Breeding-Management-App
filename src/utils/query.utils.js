/**
 * Parses a sort string like "createdAt:desc" into a Sequelize order array.
 * @param {string} sortString - The sort string from query params.
 * @param {string} defaultField - The default field to sort by.
 * @returns {Array} - Sequelize order array.
 */
exports.parseSort = (sortString, defaultField = 'created_at') => {
    if (!sortString) return [[defaultField, 'DESC']];

    const [field, order] = sortString.split(':');
    const sortOrder = (order && order.toLowerCase() === 'asc') ? 'ASC' : 'DESC';

    // Convert camelCase to snake_case for DB fields if necessary
    const dbField = field.replace(/([A-Z])/g, "_$1").toLowerCase();

    return [[dbField, sortOrder]];
};

/**
 * Calculates pagination parameters.
 * @param {string|number} page - Current page number.
 * @param {string|number} limit - Items per page.
 * @returns {Object} - { limit, offset }
 */
exports.getPagination = (page, limit) => {
    const p = parseInt(page, 10) || 1;
    const l = parseInt(limit, 10) || 50;
    const offset = (p - 1) * l;

    return { limit: l, offset };
};
