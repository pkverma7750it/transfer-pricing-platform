import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'

const inter = Inter({ subsets: ['latin'] })

export const metadata: Metadata = {
  title: 'Transfer Pricing Intelligence Platform',
  description: 'AI-powered TP automation and risk analysis',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body className={inter.className}>
        <div className="min-h-screen bg-gray-50">
          <nav className="bg-white shadow-sm border-b">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
              <div className="flex justify-between h-16">
                <div className="flex items-center">
                  <h1 className="text-xl font-bold text-gray-900">
                    TP Intelligence Platform
                  </h1>
                </div>
                <div className="flex items-center space-x-4">
                  <a href="/dashboard" className="text-gray-700 hover:text-gray-900">Dashboard</a>
                  <a href="/analysis" className="text-gray-700 hover:text-gray-900">Analysis</a>
                  <a href="/risk" className="text-gray-700 hover:text-gray-900">Risk</a>
                  <a href="/reports" className="text-gray-700 hover:text-gray-900">Reports</a>
                </div>
              </div>
            </div>
          </nav>
          <main>{children}</main>
        </div>
      </body>
    </html>
  )
}
