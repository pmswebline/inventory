exports.getNextNumber = async (db, outlet_id, module) => {
    const setting = await db.models.numbering_settings.findOne({
        where: { outlet_id, module }
    });

    if (!setting) throw new Error('Numbering not configured');

    const nextNo =
        setting.last_used_no === 0
            ? setting.start_no
            : setting.last_used_no + 1;

    const finalNo = `${setting.prefix || ''}${nextNo}${setting.postfix || ''}`;

    await setting.update({ last_used_no: nextNo });

    return finalNo;
};
