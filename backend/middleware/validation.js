import Joi from 'joi';

export const validateRegistration = (req, res, next) => {
  const schema = Joi.object({
    email: Joi.string()
      .email()
      .required()
      .messages({
        'string.email': 'Email không hợp lệ',
        'any.required': 'Email là bắt buộc'
      }),
    name: Joi.string()
      .trim()
      .min(1)
      .max(50)
      .required()
      .messages({
        'string.empty': 'Tên không được để trống',
        'string.max': 'Tên không được vượt quá 50 ký tự',
        'any.required': 'Tên là bắt buộc'
      }),
    password: Joi.string()
      .min(8)
      .max(16)
      .required()
      .messages({
        'string.min': 'Mật khẩu phải có ít nhất 8 ký tự',
        'string.max': 'Mật khẩu không được vượt quá 16 ký tự',
        'any.required': 'Mật khẩu là bắt buộc'
      }),
    confirmPassword: Joi.string()
      .valid(Joi.ref('password'))
      .required()
      .messages({
        'any.only': 'Mật khẩu xác nhận không khớp',
        'any.required': 'Xác nhận mật khẩu là bắt buộc'
      })
  });

  const { error, value } = schema.validate(req.body, { abortEarly: false });

  if (error) {
    const errors = error.details.map(detail => ({
      field: detail.path[0],
      message: detail.message
    }));

    return res.status(400).json({
      success: false,
      message: 'Dữ liệu không hợp lệ',
      errors
    });
  }

  req.validatedData = value;
  next();
};
