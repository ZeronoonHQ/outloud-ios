//
//  Supabase.swift
//  OutLoud
//
//  Created by Fort on 16/05/2025.
//


import Foundation
import Supabase

let supabase = SupabaseClient(
  supabaseURL: AppConfig.supabaseURL,
  supabaseKey: AppConfig.supabaseAnonKey
)
        
