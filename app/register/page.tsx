'use client'

import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { useRouter } from 'next/navigation'
import Link from 'next/link'
import api from '@/lib/api'

interface RegisterFormData {
  email: string
  name: string
  password: string
  confirmPassword: string
}

export default function RegisterPage() {
  const router = useRouter()
  const [isSubmitting, setIsSubmitting] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [fieldErrors, setFieldErrors] = useState<Record<string, string>>({})

  const {
    register,
    handleSubmit,
    formState: { errors },
    watch,
  } = useForm<RegisterFormData>()

  const password = watch('password')

  const onSubmit = async (data: RegisterFormData) => {
    setIsSubmitting(true)
    setError(null)
    setFieldErrors({})

    try {
      const response = await api.post('/auth/register', {
        email: data.email,
        name: data.name,
        password: data.password,
        confirmPassword: data.confirmPassword,
      })

      if (response.data.success) {
        // Show success message and redirect to login
        alert('Đăng ký thành công! Tài khoản đang chờ xác nhận.')
        router.push('/login')
      }
    } catch (err: any) {
      if (err.response?.data?.errors) {
        // Handle field-specific errors
        const errors: Record<string, string> = {}
        err.response.data.errors.forEach((error: { field: string; message: string }) => {
          errors[error.field] = error.message
        })
        setFieldErrors(errors)
      } else {
        setError(err.response?.data?.message || 'Đăng ký thất bại. Vui lòng thử lại.')
      }
    } finally {
      setIsSubmitting(false)
    }
  }

  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
      <div className="max-w-md w-full space-y-8">
        <div>
          <h2 className="mt-6 text-center text-3xl font-extrabold text-gray-900">
            Đăng Ký Tài Khoản
          </h2>
          <p className="mt-2 text-center text-sm text-gray-600">
            Đã có tài khoản?{' '}
            <Link href="/login" className="font-medium text-primary-600 hover:text-primary-500">
              Đăng nhập
            </Link>
          </p>
        </div>
        <form className="mt-8 space-y-6" onSubmit={handleSubmit(onSubmit)}>
          {error && (
            <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded">
              {error}
            </div>
          )}

          <div className="rounded-md shadow-sm -space-y-px">
            <div>
              <label htmlFor="email" className="sr-only">
                Email
              </label>
              <input
                {...register('email', {
                  required: 'Email là bắt buộc',
                  pattern: {
                    value: /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i,
                    message: 'Email không hợp lệ',
                  },
                })}
                type="email"
                autoComplete="email"
                className={`appearance-none rounded-none relative block w-full px-3 py-2 border ${
                  errors.email || fieldErrors.email
                    ? 'border-red-300'
                    : 'border-gray-300'
                } placeholder-gray-500 text-gray-900 rounded-t-md focus:outline-none focus:ring-primary-500 focus:border-primary-500 focus:z-10 sm:text-sm`}
                placeholder="Email"
              />
              {(errors.email || fieldErrors.email) && (
                <p className="mt-1 text-sm text-red-600">
                  {errors.email?.message || fieldErrors.email}
                </p>
              )}
            </div>

            <div>
              <label htmlFor="name" className="sr-only">
                Tên
              </label>
              <input
                {...register('name', {
                  required: 'Tên là bắt buộc',
                  maxLength: {
                    value: 50,
                    message: 'Tên không được vượt quá 50 ký tự',
                  },
                })}
                type="text"
                autoComplete="name"
                className={`appearance-none rounded-none relative block w-full px-3 py-2 border ${
                  errors.name || fieldErrors.name
                    ? 'border-red-300'
                    : 'border-gray-300'
                } placeholder-gray-500 text-gray-900 focus:outline-none focus:ring-primary-500 focus:border-primary-500 focus:z-10 sm:text-sm`}
                placeholder="Tên"
              />
              {(errors.name || fieldErrors.name) && (
                <p className="mt-1 text-sm text-red-600">
                  {errors.name?.message || fieldErrors.name}
                </p>
              )}
            </div>

            <div>
              <label htmlFor="password" className="sr-only">
                Mật khẩu
              </label>
              <input
                {...register('password', {
                  required: 'Mật khẩu là bắt buộc',
                  minLength: {
                    value: 8,
                    message: 'Mật khẩu phải có ít nhất 8 ký tự',
                  },
                  maxLength: {
                    value: 16,
                    message: 'Mật khẩu không được vượt quá 16 ký tự',
                  },
                })}
                type="password"
                autoComplete="new-password"
                className={`appearance-none rounded-none relative block w-full px-3 py-2 border ${
                  errors.password || fieldErrors.password
                    ? 'border-red-300'
                    : 'border-gray-300'
                } placeholder-gray-500 text-gray-900 focus:outline-none focus:ring-primary-500 focus:border-primary-500 focus:z-10 sm:text-sm`}
                placeholder="Mật khẩu"
              />
              {(errors.password || fieldErrors.password) && (
                <p className="mt-1 text-sm text-red-600">
                  {errors.password?.message || fieldErrors.password}
                </p>
              )}
            </div>

            <div>
              <label htmlFor="confirmPassword" className="sr-only">
                Xác nhận mật khẩu
              </label>
              <input
                {...register('confirmPassword', {
                  required: 'Xác nhận mật khẩu là bắt buộc',
                  validate: (value) =>
                    value === password || 'Mật khẩu xác nhận không khớp',
                })}
                type="password"
                autoComplete="new-password"
                className={`appearance-none rounded-none relative block w-full px-3 py-2 border ${
                  errors.confirmPassword || fieldErrors.confirmPassword
                    ? 'border-red-300'
                    : 'border-gray-300'
                } placeholder-gray-500 text-gray-900 rounded-b-md focus:outline-none focus:ring-primary-500 focus:border-primary-500 focus:z-10 sm:text-sm`}
                placeholder="Xác nhận mật khẩu"
              />
              {(errors.confirmPassword || fieldErrors.confirmPassword) && (
                <p className="mt-1 text-sm text-red-600">
                  {errors.confirmPassword?.message || fieldErrors.confirmPassword}
                </p>
              )}
            </div>
          </div>

          <div>
            <button
              type="submit"
              disabled={isSubmitting}
              className="group relative w-full flex justify-center py-2 px-4 border border-transparent text-sm font-medium rounded-md text-white bg-primary-600 hover:bg-primary-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-primary-500 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {isSubmitting ? 'Đang xử lý...' : 'Đăng Ký'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
