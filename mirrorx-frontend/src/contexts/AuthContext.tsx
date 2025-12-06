// src/contexts/AuthContext.tsx
import React, { createContext, useContext, useEffect, useState } from 'react'
import { onAuthStateChange, signIn, signOut, signUp } from '../lib/supabase'

interface User {
  id: string
  email?: string
}

interface AuthContextType {
  user: User | null
  loading: boolean
  signIn: (email: string, password: string) => Promise<any>
  signUp: (email: string, password: string) => Promise<any>
  signOut: () => Promise<any>
}

const AuthContext = createContext<AuthContextType | undefined>(undefined)

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [user, setUser] = useState<User | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    // Set up auth state listener
    let subscription: any = null
    
    const initAuth = async () => {
      try {
        subscription = await onAuthStateChange((authUser: any) => {
          if (authUser) {
            setUser({ id: authUser.id, email: authUser.email })
          } else {
            setUser(null)
          }
          setLoading(false)
        })
      } catch (error) {
        console.warn('Auth initialization error:', error)
        setLoading(false)
      }
    }

    initAuth()

    return () => {
      if (subscription?.unsubscribe) {
        subscription.unsubscribe()
      }
    }
  }, [])

  return (
    <AuthContext.Provider
      value={{
        user,
        loading,
        signIn,
        signUp,
        signOut,
      }}
    >
      {children}
    </AuthContext.Provider>
  )
}

export const useAuth = () => {
  const context = useContext(AuthContext)
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider')
  }
  return context
}
