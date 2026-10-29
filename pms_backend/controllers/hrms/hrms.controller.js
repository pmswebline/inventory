const { Op } = require('sequelize');

function toNumber(value, fallback = 0) {
    const num = Number(value);
    return Number.isFinite(num) ? num : fallback;
}

function daysBetween(fromDate, toDate) {
    const start = new Date(fromDate);
    const end = new Date(toDate);
    const days = [];
    for (let d = new Date(start); d <= end; d.setDate(d.getDate() + 1)) {
        days.push(new Date(d).toISOString().slice(0, 10));
    }
    return days;
}

function minutesFromTime(value) {
    if (!value || typeof value !== 'string') return 0;
    const [h, m] = value.split(':').map((v) => parseInt(v, 10) || 0);
    return (h * 60) + m;
}

function timeFromMinutes(totalMinutes) {
    const safe = Math.max(0, Math.round(totalMinutes || 0));
    const h = String(Math.floor(safe / 60)).padStart(2, '0');
    const m = String(safe % 60).padStart(2, '0');
    return `${h}:${m}`;
}

function computeWorkedMinutes(inTime, outTime, breakMinutes = 0) {
    if (!inTime || !outTime) return 0;
    const worked = minutesFromTime(outTime) - minutesFromTime(inTime) - toNumber(breakMinutes);
    return Math.max(0, worked);
}

function buildNextCode(prefix, lastCode, digits = 3) {
    const pattern = new RegExp(`${prefix}(\\d+)`, 'i');
    let next = 1;

    if (lastCode) {
        const match = String(lastCode).match(pattern);
        if (match) {
            next = (parseInt(match[1], 10) || 0) + 1;
        } else {
            const extracted = parseInt(String(lastCode).replace(/[^\d]/g, ''), 10);
            if (Number.isFinite(extracted)) next = extracted + 1;
        }
    }

    return `${prefix}${String(next).padStart(digits, '0')}`;
}

async function getNextCode(db, modelName, prefix, outlet_id) {
    const last = await db.models[modelName].findOne({
        where: { outlet_id },
        order: [['id', 'DESC']],
        attributes: ['code_field']
    });
    return buildNextCode(prefix, last?.code_field);
}

async function getEmployeeBalance(db, employeeId, leaveTypeId) {
    const leaveType = leaveTypeId
        ? await db.models.hrms_leave_types.findByPk(leaveTypeId)
        : null;

    if (!leaveType) {
        return { paid: false, available: 0, quota: 0, used: 0 };
    }

    const usedLeaves = await db.models.hrms_leave_requests.sum('total_days', {
        where: {
            employee_id: employeeId,
            leave_type_id: leaveTypeId,
            status: 'APPROVED'
        }
    });

    const quota = toNumber(leaveType.quota_days);
    const used = toNumber(usedLeaves);

    return {
        paid: !!leaveType.is_paid,
        available: Math.max(0, quota - used),
        quota,
        used
    };
}

exports.dashboard = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const db = req.propertyDb;

        const [employees, leaveTypes, shifts, salaryGrades, attendance, leaveRequests, payrollRuns] = await Promise.all([
            db.models.hrms_employees.count({ where: { outlet_id } }),
            db.models.hrms_leave_types.count({ where: { outlet_id, active: true } }),
            db.models.hrms_shifts.count({ where: { outlet_id, active: true } }),
            db.models.hrms_salary_grades.count({ where: { outlet_id, active: true } }),
            db.models.hrms_attendance_records.count({ where: { outlet_id } }),
            db.models.hrms_leave_requests.count({ where: { outlet_id } }),
            db.models.hrms_payroll_runs.count({ where: { outlet_id } })
        ]);

        res.json({
            success: true,
            data: {
                summary: {
                    employees,
                    leaveTypes,
                    shifts,
                    salaryGrades,
                    attendance,
                    leaveRequests,
                    payrollRuns
                }
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listEmployees = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const db = req.propertyDb;
        const { q } = req.query;
        const where = { outlet_id };

        if (q) {
            const search = q.trim();
            where[Op.or] = [
                { employee_code: { [Op.iLike]: `%${search}%` } },
                { employee_name: { [Op.iLike]: `%${search}%` } },
                { phone: { [Op.iLike]: `%${search}%` } },
                { email: { [Op.iLike]: `%${search}%` } }
            ];
        }

        const data = await db.models.hrms_employees.findAll({
            where,
            order: [['employee_name', 'ASC']]
        });

        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.getNextEmployeeCode = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const last = await req.propertyDb.models.hrms_employees.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['employee_code']
        });
        res.json({
            success: true,
            data: buildNextCode('EMP', last?.employee_code, 4)
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveEmployee = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const lastEmployee = await db.models.hrms_employees.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['employee_code']
        });
        const payload = {
            outlet_id,
            user_id: req.body.user_id ?? null,
            employee_code: req.body.employee_code || buildNextCode('EMP', lastEmployee?.employee_code, 4),
            employee_name: req.body.employee_name,
            father_name: req.body.father_name,
            dob: req.body.dob || null,
            phone: req.body.phone,
            email: req.body.email,
            join_date: req.body.join_date || null,
            designation_id: req.body.designation_id || null,
            department_id: req.body.department_id || null,
            designation: req.body.designation || null,
            department: req.body.department || null,
            city: req.body.city || null,
            state: req.body.state || null,
            pincode: req.body.pincode || null,
            bank_name: req.body.bank_name || null,
            ifsc: req.body.ifsc || null,
            bank_account: req.body.bank_account || null,
            epf_no: req.body.epf_no || null,
            pan_no: req.body.pan_no || null,
            aadhar_no: req.body.aadhar_no || null,
            salary_grade_id: req.body.salary_grade_id || null,
            shift_id: req.body.shift_id || null,
            leave_policy_id: req.body.leave_policy_id || null,
            loan_limit: toNumber(req.body.loan_limit),
            salary_amount: toNumber(req.body.salary_amount),
            address: req.body.address,
            status: req.body.status || 'ACTIVE'
        };

        let employee = null;
        let created = false;

        if (req.body.id) {
            employee = await db.models.hrms_employees.findOne({
                where: { id: req.body.id, outlet_id }
            });
            if (!employee) {
                return res.status(404).json({ success: false, message: 'Employee not found' });
            }
            await employee.update(payload);
        } else {
            [employee, created] = await db.models.hrms_employees.findOrCreate({
                where: {
                    outlet_id,
                    employee_code: payload.employee_code
                },
                defaults: payload
            });

            if (!created) {
                await employee.update(payload);
            }
        }

        res.json({ success: true, data: employee, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listDepartments = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_departments.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['department_name', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveDepartment = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const payload = {
            outlet_id,
            department_code: req.body.department_code || null,
            department_name: req.body.department_name,
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_departments.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Department not found' });
            }
            await record.update(payload);
        } else {
            const last = await db.models.hrms_departments.findOne({
                where: { outlet_id },
                order: [['id', 'DESC']],
                attributes: ['department_code']
            });
            payload.department_code = payload.department_code || buildNextCode('DPT', last?.department_code, 3);
            [record, created] = await db.models.hrms_departments.findOrCreate({
                where: { outlet_id, department_code: payload.department_code },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteDepartment = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_departments.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Department not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Department deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listDesignations = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_designations.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['designation_name', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveDesignation = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const payload = {
            outlet_id,
            designation_code: req.body.designation_code || null,
            designation_name: req.body.designation_name,
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_designations.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Designation not found' });
            }
            await record.update(payload);
        } else {
            const last = await db.models.hrms_designations.findOne({
                where: { outlet_id },
                order: [['id', 'DESC']],
                attributes: ['designation_code']
            });
            payload.designation_code = payload.designation_code || buildNextCode('DSG', last?.designation_code, 3);
            [record, created] = await db.models.hrms_designations.findOrCreate({
                where: { outlet_id, designation_code: payload.designation_code },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteDesignation = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_designations.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Designation not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Designation deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.updateEmployee = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const employee = await db.models.hrms_employees.findOne({
            where: { id: req.params.id, outlet_id }
        });

        if (!employee) {
            return res.status(404).json({ success: false, message: 'Employee not found' });
        }

        await employee.update(req.body);
        res.json({ success: true, data: employee });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.terminateEmployee = async (req, res) => {
    try {
        const employee = await req.propertyDb.models.hrms_employees.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });

        if (!employee) {
            return res.status(404).json({ success: false, message: 'Employee not found' });
        }

        await employee.update({ status: 'TERMINATED' });
        res.json({ success: true, data: employee, message: 'Employee terminated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listLeaveTypes = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_leave_types.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['leave_name', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveLeaveType = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const last = await db.models.hrms_leave_types.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['leave_code']
        });
        const payload = {
            outlet_id,
            leave_code: req.body.leave_code || buildNextCode('LV', last?.leave_code, 3),
            leave_name: req.body.leave_name,
            is_paid: !!req.body.is_paid,
            quota_days: toNumber(req.body.quota_days),
            carry_forward: !!req.body.carry_forward,
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_leave_types.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Leave type not found' });
            }
            await record.update(payload);
        } else {
            [record, created] = await db.models.hrms_leave_types.findOrCreate({
                where: { outlet_id, leave_code: payload.leave_code },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteLeaveType = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_leave_types.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Leave type not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Leave type deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listShifts = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_shifts.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['shift_name', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveShift = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const last = await db.models.hrms_shifts.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['shift_code']
        });
        const payload = {
            outlet_id,
            shift_code: req.body.shift_code || buildNextCode('SFT', last?.shift_code, 3),
            shift_name: req.body.shift_name,
            weekdays: Array.isArray(req.body.weekdays) ? req.body.weekdays : [],
            start_time: req.body.start_time,
            end_time: req.body.end_time,
            break_minutes: toNumber(req.body.break_minutes),
            required_hours: toNumber(req.body.required_hours, 8),
            overtime_after_hours: toNumber(req.body.overtime_after_hours, 8),
            half_day_hours: toNumber(req.body.half_day_hours, 4),
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_shifts.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Shift not found' });
            }
            await record.update(payload);
        } else {
            [record, created] = await db.models.hrms_shifts.findOrCreate({
                where: { outlet_id, shift_code: payload.shift_code },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteShift = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_shifts.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Shift not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Shift deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listSalaryComponents = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_salary_components.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['component_name', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveSalaryComponent = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const last = await db.models.hrms_salary_components.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['component_code']
        });
        const payload = {
            outlet_id,
            component_code: req.body.component_code || buildNextCode('CMP', last?.component_code, 3),
            component_name: req.body.component_name,
            component_type: req.body.component_type,
            calculation_type: req.body.calculation_type || 'AMOUNT',
            amount: toNumber(req.body.amount),
            percentage: toNumber(req.body.percentage),
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_salary_components.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Salary component not found' });
            }
            await record.update(payload);
        } else {
            [record, created] = await db.models.hrms_salary_components.findOrCreate({
                where: { outlet_id, component_code: payload.component_code },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteSalaryComponent = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_salary_components.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Salary component not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Salary component deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listSalaryGrades = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_salary_grades.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['grade_name', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveSalaryGrade = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const last = await db.models.hrms_salary_grades.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['grade_code']
        });
        const payload = {
            outlet_id,
            grade_code: req.body.grade_code || buildNextCode('GRD', last?.grade_code, 3),
            grade_name: req.body.grade_name,
            basic_salary: toNumber(req.body.basic_salary),
            component_ids: Array.isArray(req.body.component_ids) ? req.body.component_ids : [],
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_salary_grades.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Salary grade not found' });
            }
            await record.update(payload);
        } else {
            [record, created] = await db.models.hrms_salary_grades.findOrCreate({
                where: { outlet_id, grade_code: payload.grade_code },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteSalaryGrade = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_salary_grades.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Salary grade not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Salary grade deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listHolidays = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_holidays.findAll({
            where: { outlet_id: req.user.outlet_id, active: true },
            order: [['holiday_date', 'ASC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveHoliday = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const payload = {
            outlet_id,
            holiday_name: req.body.holiday_name,
            holiday_date: req.body.holiday_date,
            is_paid: req.body.is_paid !== false,
            applies_to: req.body.applies_to || 'ALL',
            notes: req.body.notes,
            active: req.body.active !== false
        };

        let record;
        let created = false;
        if (req.body.id) {
            record = await db.models.hrms_holidays.findOne({ where: { id: req.body.id, outlet_id } });
            if (!record) {
                return res.status(404).json({ success: false, message: 'Holiday not found' });
            }
            await record.update(payload);
        } else {
            [record, created] = await db.models.hrms_holidays.findOrCreate({
                where: { outlet_id, holiday_date: payload.holiday_date, holiday_name: payload.holiday_name },
                defaults: payload
            });
            if (!created) await record.update(payload);
        }
        res.json({ success: true, data: record, created });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteHoliday = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_holidays.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });
        if (!record) {
            return res.status(404).json({ success: false, message: 'Holiday not found' });
        }
        await record.update({ active: false });
        res.json({ success: true, message: 'Holiday deactivated' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listAttendance = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { month, year } = req.query;
        const where = { outlet_id };

        if (month && year) {
            const start = `${year}-${String(month).padStart(2, '0')}-01`;
            const endDate = new Date(Number(year), Number(month), 0);
            const end = endDate.toISOString().slice(0, 10);
            where.attendance_date = { [Op.between]: [start, end] };
        }

        const data = await req.propertyDb.models.hrms_attendance_records.findAll({
            where,
            order: [['attendance_date', 'DESC'], ['employee_id', 'ASC']]
        });

        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveAttendance = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const employee = await db.models.hrms_employees.findOne({
            where: { id: req.body.employee_id, outlet_id }
        });

        if (!employee) {
            return res.status(404).json({ success: false, message: 'Employee not found' });
        }

        const shift = employee.shift_id
            ? await db.models.hrms_shifts.findByPk(employee.shift_id)
            : null;

        const requiredHours = toNumber(req.body.required_hours, shift ? toNumber(shift.required_hours, 8) : 8);
        const requiredMinutes = Math.round(requiredHours * 60);
        const inTime = req.body.in_time || (shift ? shift.start_time : null);
        const outTime = req.body.out_time || (shift ? shift.end_time : null);
        const workedMinutes = req.body.worked_minutes != null
            ? toNumber(req.body.worked_minutes)
            : computeWorkedMinutes(inTime, outTime, shift ? shift.break_minutes : 0);
        const overtimeMinutes = req.body.overtime_minutes != null
            ? toNumber(req.body.overtime_minutes)
            : Math.max(0, workedMinutes - requiredMinutes);
        const lessMinutes = req.body.less_minutes != null
            ? toNumber(req.body.less_minutes)
            : Math.max(0, requiredMinutes - workedMinutes);
        const status = req.body.status || 'P';

        const payload = {
            outlet_id,
            employee_id: employee.id,
            attendance_date: req.body.attendance_date,
            status,
            in_time: inTime,
            out_time: outTime,
            shift_start: shift ? shift.start_time : null,
            shift_end: shift ? shift.end_time : null,
            required_minutes: requiredMinutes,
            worked_minutes: workedMinutes,
            overtime_minutes: overtimeMinutes,
            less_minutes: lessMinutes,
            leave_type_id: req.body.leave_type_id || null,
            holiday_name: req.body.holiday_name || null,
            remarks: req.body.remarks || null,
            finalized: !!req.body.finalized
        };

        const [record, created] = await db.models.hrms_attendance_records.findOrCreate({
            where: {
                outlet_id,
                employee_id: employee.id,
                attendance_date: payload.attendance_date
            },
            defaults: payload
        });

        if (!created && !record.finalized) {
            await record.update(payload);
        }

        await db.models.hrms_attendance_logs.create({
            outlet_id,
            employee_id: employee.id,
            attendance_date: payload.attendance_date,
            action_type: created ? 'CREATE' : 'UPDATE',
            payload,
            created_by: req.user.user_id
        });

        res.json({ success: true, data: record });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listAttendanceLogs = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { employee_id, attendance_date } = req.query;
        const where = { outlet_id };
        if (employee_id) where.employee_id = employee_id;
        if (attendance_date) where.attendance_date = attendance_date;

        const data = await req.propertyDb.models.hrms_attendance_logs.findAll({
            where,
            order: [['created_at', 'DESC']]
        });

        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listLeaveRequests = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_leave_requests.findAll({
            where: { outlet_id: req.user.outlet_id },
            order: [['from_date', 'DESC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.getNextLeaveRequestCode = async (req, res) => {
    res.json({ success: true, data: buildNextCode('LR', null, 4) });
};

exports.saveLeaveRequest = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const totalDays = req.body.total_days != null
            ? toNumber(req.body.total_days)
            : daysBetween(req.body.from_date, req.body.to_date).length;

        const leaveType = req.body.leave_type_id
            ? await db.models.hrms_leave_types.findByPk(req.body.leave_type_id)
            : null;

        const balance = req.body.leave_type_id
            ? await getEmployeeBalance(db, req.body.employee_id, req.body.leave_type_id)
            : { paid: false, available: 0 };

        const payload = {
            outlet_id,
            employee_id: req.body.employee_id,
            leave_type_id: req.body.leave_type_id || null,
            from_date: req.body.from_date,
            to_date: req.body.to_date,
            total_days: totalDays,
            status: req.body.status || 'PENDING',
            is_paid: leaveType ? !!leaveType.is_paid : false,
            reason: req.body.reason,
            approved_by: null
        };

        const record = await db.models.hrms_leave_requests.create(payload);
        res.json({
            success: true,
            data: record,
            balance
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.approveLeave = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const leaveRequest = await db.models.hrms_leave_requests.findOne({
            where: { id: req.params.id, outlet_id }
        });

        if (!leaveRequest) {
            return res.status(404).json({ success: false, message: 'Leave request not found' });
        }

        const leaveType = leaveRequest.leave_type_id
            ? await db.models.hrms_leave_types.findByPk(leaveRequest.leave_type_id)
            : null;
        const balance = leaveRequest.leave_type_id
            ? await getEmployeeBalance(db, leaveRequest.employee_id, leaveRequest.leave_type_id)
            : { paid: false, available: 0 };

        const approved = req.body.status === 'APPROVED';
        await leaveRequest.update({
            status: approved ? 'APPROVED' : 'REJECTED',
            is_paid: approved && leaveType ? !!leaveType.is_paid && balance.available >= leaveRequest.total_days : false,
            approved_by: req.user.user_id
        });

        if (approved) {
            const approvedDates = daysBetween(leaveRequest.from_date, leaveRequest.to_date);
            for (const day of approvedDates) {
                await db.models.hrms_attendance_records.findOrCreate({
                    where: {
                        outlet_id,
                        employee_id: leaveRequest.employee_id,
                        attendance_date: day
                    },
                    defaults: {
                        outlet_id,
                        employee_id: leaveRequest.employee_id,
                        attendance_date: day,
                        status: leaveRequest.is_paid && balance.available >= leaveRequest.total_days ? 'L' : 'UL',
                        leave_type_id: leaveRequest.leave_type_id,
                        remarks: 'Auto assigned from approved leave'
                    }
                });
            }
        }

        res.json({ success: true, data: leaveRequest });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listLoans = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_employee_loans.findAll({
            where: { outlet_id: req.user.outlet_id },
            order: [['created_at', 'DESC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveLoan = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const payload = {
            outlet_id,
            employee_id: req.body.employee_id,
            loan_title: req.body.loan_title,
            amount: toNumber(req.body.amount),
            emi_amount: toNumber(req.body.emi_amount),
            start_date: req.body.start_date,
            balance_amount: toNumber(req.body.balance_amount, toNumber(req.body.amount)),
            status: req.body.status || 'ACTIVE'
        };

        const record = await db.models.hrms_employee_loans.create(payload);
        res.json({ success: true, data: record });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listBonusAdjustments = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_bonus_adjustments.findAll({
            where: { outlet_id: req.user.outlet_id },
            order: [['created_at', 'DESC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.saveBonusAdjustment = async (req, res) => {
    try {
        const record = await req.propertyDb.models.hrms_bonus_adjustments.create({
            outlet_id: req.user.outlet_id,
            employee_id: req.body.employee_id || null,
            salary_grade_id: req.body.salary_grade_id || null,
            adjustment_type: req.body.adjustment_type,
            amount: toNumber(req.body.amount),
            percentage: toNumber(req.body.percentage),
            effective_month: toNumber(req.body.effective_month),
            effective_year: toNumber(req.body.effective_year),
            status: req.body.status || 'PENDING',
            reason: req.body.reason,
            approved_by: null
        });
        res.json({ success: true, data: record });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.getNextMasterCodes = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const [leave, shift, grade, component, department, designation] = await Promise.all([
            req.propertyDb.models.hrms_leave_types.findOne({ where: { outlet_id }, order: [['id', 'DESC']], attributes: ['leave_code'] }),
            req.propertyDb.models.hrms_shifts.findOne({ where: { outlet_id }, order: [['id', 'DESC']], attributes: ['shift_code'] }),
            req.propertyDb.models.hrms_salary_grades.findOne({ where: { outlet_id }, order: [['id', 'DESC']], attributes: ['grade_code'] }),
            req.propertyDb.models.hrms_salary_components.findOne({ where: { outlet_id }, order: [['id', 'DESC']], attributes: ['component_code'] }),
            req.propertyDb.models.hrms_departments.findOne({ where: { outlet_id }, order: [['id', 'DESC']], attributes: ['department_code'] }),
            req.propertyDb.models.hrms_designations.findOne({ where: { outlet_id }, order: [['id', 'DESC']], attributes: ['designation_code'] }),
        ]);

        res.json({
            success: true,
            data: {
                leave_code: buildNextCode('LV', leave?.leave_code, 3),
                shift_code: buildNextCode('SFT', shift?.shift_code, 3),
                grade_code: buildNextCode('GRD', grade?.grade_code, 3),
                component_code: buildNextCode('CMP', component?.component_code, 3),
                department_code: buildNextCode('DPT', department?.department_code, 3),
                designation_code: buildNextCode('DSG', designation?.designation_code, 3),
                employee_code: buildNextCode('EMP', null, 4),
                leave_request_code: buildNextCode('LR', null, 4)
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.approveBonusAdjustment = async (req, res) => {
    try {
        const db = req.propertyDb;
        const record = await db.models.hrms_bonus_adjustments.findOne({
            where: { id: req.params.id, outlet_id: req.user.outlet_id }
        });

        if (!record) {
            return res.status(404).json({ success: false, message: 'Adjustment not found' });
        }

        await record.update({
            status: req.body.status || 'APPROVED',
            approved_by: req.user.user_id
        });

        res.json({ success: true, data: record });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.listPayrollRuns = async (req, res) => {
    try {
        const data = await req.propertyDb.models.hrms_payroll_runs.findAll({
            where: { outlet_id: req.user.outlet_id },
            order: [['payroll_year', 'DESC'], ['payroll_month', 'DESC']]
        });
        res.json({ success: true, data });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.previewPayroll = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const payrollMonth = toNumber(req.query.month);
        const payrollYear = toNumber(req.query.year);
        const employees = await db.models.hrms_employees.findAll({
            where: { outlet_id, status: 'ACTIVE' }
        });

        const records = await db.models.hrms_attendance_records.findAll({
            where: {
                outlet_id,
                attendance_date: {
                    [Op.between]: [
                        `${payrollYear}-${String(payrollMonth).padStart(2, '0')}-01`,
                        new Date(payrollYear, payrollMonth, 0).toISOString().slice(0, 10)
                    ]
                }
            }
        });

        const leaves = await db.models.hrms_leave_requests.findAll({
            where: {
                outlet_id,
                status: 'APPROVED',
                [Op.or]: [
                    {
                        from_date: { [Op.between]: [
                            `${payrollYear}-${String(payrollMonth).padStart(2, '0')}-01`,
                            new Date(payrollYear, payrollMonth, 0).toISOString().slice(0, 10)
                        ] }
                    }
                ]
            }
        });

        const payroll = employees.map((employee) => {
            const employeeRecords = records.filter((r) => Number(r.employee_id) === Number(employee.id));
            const grade = employee.salary_grade_id
                ? db.models.hrms_salary_grades.findByPk(employee.salary_grade_id)
                : null;
            const basicSalary = toNumber(employee.salary_amount);
            const presentCount = employeeRecords.filter((r) => r.status === 'P').length;
            const absentCount = employeeRecords.filter((r) => r.status === 'A').length;
            const paidLeaveCount = employeeRecords.filter((r) => r.status === 'L').length;
            const unpaidLeaveCount = employeeRecords.filter((r) => r.status === 'UL').length;
            const overtimeMinutes = employeeRecords.reduce((sum, r) => sum + toNumber(r.overtime_minutes), 0);
            const lessMinutes = employeeRecords.reduce((sum, r) => sum + toNumber(r.less_minutes), 0);
            const workedMinutes = employeeRecords.reduce((sum, r) => sum + toNumber(r.worked_minutes), 0);
            const requiredMinutes = employeeRecords.reduce((sum, r) => sum + toNumber(r.required_minutes), 0);

            const workingDays = Math.max(employeeRecords.length, presentCount + absentCount + paidLeaveCount + unpaidLeaveCount);
            const dailyRate = workingDays > 0 ? basicSalary / workingDays : 0;
            const overtimeAmount = (overtimeMinutes / 60) * (dailyRate / 8);
            const lessTimeAmount = (lessMinutes / 60) * (dailyRate / 8);
            const unpaidLeaveAmount = unpaidLeaveCount * dailyRate;
            const absentAmount = absentCount * dailyRate;
            const net = basicSalary + overtimeAmount - lessTimeAmount - unpaidLeaveAmount - absentAmount;

            return {
                employee_id: employee.id,
                employee_name: employee.employee_name,
                employee_code: employee.employee_code,
                designation: employee.designation,
                basic_salary: basicSalary,
                present_count: presentCount,
                absent_count: absentCount,
                paid_leave_count: paidLeaveCount,
                unpaid_leave_count: unpaidLeaveCount,
                overtime_minutes: overtimeMinutes,
                less_minutes: lessMinutes,
                worked_minutes: workedMinutes,
                required_minutes: requiredMinutes,
                gross_salary: basicSalary + overtimeAmount,
                net_salary: net,
                shift_id: employee.shift_id,
                salary_grade_id: employee.salary_grade_id
            };
        });

        res.json({
            success: true,
            data: payroll,
            leavesCount: leaves.length
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.createPayrollRun = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const payrollMonth = toNumber(req.body.payroll_month);
        const payrollYear = toNumber(req.body.payroll_year);

        const run = await db.models.hrms_payroll_runs.create({
            outlet_id,
            payroll_month: payrollMonth,
            payroll_year: payrollYear,
            status: req.body.status || 'DRAFT',
            note: req.body.note,
            total_employees: toNumber(req.body.total_employees)
        });

        res.json({ success: true, data: run });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.finalizePayrollRun = async (req, res) => {
    try {
        const db = req.propertyDb;
        const outlet_id = req.user.outlet_id;
        const run = await db.models.hrms_payroll_runs.findOne({
            where: { id: req.params.id, outlet_id }
        });
        if (!run) {
            return res.status(404).json({ success: false, message: 'Payroll run not found' });
        }

        await run.update({
            status: req.body.status || 'APPROVED',
            approved_by: req.user.user_id
        });

        res.json({ success: true, data: run });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.getLeaveBalance = async (req, res) => {
    try {
        const balance = await getEmployeeBalance(req.propertyDb, req.params.employeeId, req.query.leave_type_id);
        res.json({ success: true, data: balance });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.getShiftTimePreview = async (req, res) => {
    try {
        const shift = await req.propertyDb.models.hrms_shifts.findByPk(req.params.id);
        if (!shift) {
            return res.status(404).json({ success: false, message: 'Shift not found' });
        }

        res.json({
            success: true,
            data: {
                start_time: shift.start_time,
                end_time: shift.end_time,
                required_hours: toNumber(shift.required_hours, 8),
                break_minutes: toNumber(shift.break_minutes),
                overtime_after_hours: toNumber(shift.overtime_after_hours, 8),
                half_day_hours: toNumber(shift.half_day_hours, 4),
                weekdays: shift.weekdays || []
            }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.eachDay = daysBetween;
exports._helpers = {
    daysBetween,
    minutesFromTime,
    timeFromMinutes,
    computeWorkedMinutes
};
