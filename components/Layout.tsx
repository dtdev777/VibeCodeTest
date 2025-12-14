'use client'

import Link from 'next/link'
import { usePathname } from 'next/navigation'
import { useAuth } from '@/contexts/AuthContext'

export default function Layout({ children }: { children: React.ReactNode }) {
  const pathname = usePathname()
  const { user } = useAuth()

  const isActive = (path: string) => pathname === path

  return (
    <div className="min-h-screen flex flex-col">
      {/* Navigation */}
      <nav className="bg-white shadow-md">
        <div className="container mx-auto px-4">
          <div className="flex justify-between items-center h-16">
            <Link href="/" className="text-2xl font-bold text-primary-600">
              Thư Viện
            </Link>
            
            <div className="flex items-center gap-6">
              {user ? (
                <>
                  <Link
                    href="/dashboard"
                    className={`px-4 py-2 rounded-lg transition-colors ${
                      isActive('/dashboard')
                        ? 'bg-primary-600 text-white'
                        : 'text-gray-700 hover:bg-primary-50'
                    }`}
                  >
                    Dashboard
                  </Link>
                  <span className="text-gray-700">{user.name}</span>
                </>
              ) : (
                <>
                  <Link
                    href="/login"
                    className={`px-4 py-2 rounded-lg transition-colors ${
                      isActive('/login')
                        ? 'bg-primary-600 text-white'
                        : 'text-gray-700 hover:bg-primary-50'
                    }`}
                  >
                    Đăng Nhập
                  </Link>
                  <Link
                    href="/register"
                    className={`px-4 py-2 rounded-lg transition-colors ${
                      isActive('/register')
                        ? 'bg-primary-600 text-white'
                        : 'bg-primary-600 text-white hover:bg-primary-700'
                    }`}
                  >
                    Đăng Ký
                  </Link>
                </>
              )}
            </div>
          </div>
        </div>
      </nav>

      {/* Main Content */}
      <main className="flex-1">
        {children}
      </main>

      {/* Footer */}
      <footer className="bg-gray-800 text-white py-8 mt-auto">
        <div className="container mx-auto px-4 text-center">
          <p>&copy; 2024 Hệ Thống Quản Lý Thư Viện. Tất cả quyền được bảo lưu.</p>
        </div>
      </footer>
    </div>
  )
}
