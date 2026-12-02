export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.1"
  }
  public: {
    Tables: {
      approval_requests: {
        Row: {
          assigned_approver: string | null
          company_id: string
          created_at: string
          decided_at: string | null
          decided_by: string | null
          decision_note: string | null
          entity_id: string
          entity_type: string
          id: string
          requested_by: string
          status: string
        }
        Insert: {
          assigned_approver?: string | null
          company_id: string
          created_at?: string
          decided_at?: string | null
          decided_by?: string | null
          decision_note?: string | null
          entity_id: string
          entity_type: string
          id?: string
          requested_by: string
          status?: string
        }
        Update: {
          assigned_approver?: string | null
          company_id?: string
          created_at?: string
          decided_at?: string | null
          decided_by?: string | null
          decision_note?: string | null
          entity_id?: string
          entity_type?: string
          id?: string
          requested_by?: string
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "approval_requests_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      audit_logs: {
        Row: {
          actor_id: string | null
          company_id: string
          id: string
          occurred_at: string
          operation: string
          record_id: string | null
          request_id: string | null
          table_name: string
        }
        Insert: {
          actor_id?: string | null
          company_id: string
          id?: string
          occurred_at?: string
          operation: string
          record_id?: string | null
          request_id?: string | null
          table_name: string
        }
        Update: {
          actor_id?: string | null
          company_id?: string
          id?: string
          occurred_at?: string
          operation?: string
          record_id?: string | null
          request_id?: string | null
          table_name?: string
        }
        Relationships: [
          {
            foreignKeyName: "audit_logs_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      booking_services: {
        Row: {
          booking_id: string
          confirmation_reference: string | null
          cost_inr: number
          currency: string
          description: string
          fx_to_inr: number
          id: string
          service_date: string | null
          service_type: string
          status: string
          supplier_cost: number
          supplier_id: string | null
        }
        Insert: {
          booking_id: string
          confirmation_reference?: string | null
          cost_inr?: number
          currency?: string
          description: string
          fx_to_inr?: number
          id?: string
          service_date?: string | null
          service_type: string
          status?: string
          supplier_cost?: number
          supplier_id?: string | null
        }
        Update: {
          booking_id?: string
          confirmation_reference?: string | null
          cost_inr?: number
          currency?: string
          description?: string
          fx_to_inr?: number
          id?: string
          service_date?: string | null
          service_type?: string
          status?: string
          supplier_cost?: number
          supplier_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "booking_services_booking_id_fkey"
            columns: ["booking_id"]
            isOneToOne: false
            referencedRelation: "bookings"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "booking_services_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      bookings: {
        Row: {
          accepted_quote_id: string | null
          booking_reference: string
          company_id: string
          created_at: string
          created_by: string | null
          customer_id: string | null
          departure_date: string | null
          destination: string
          id: string
          return_date: string | null
          selling_price_inr: number
          status: string
          travellers: number
          updated_at: string
        }
        Insert: {
          accepted_quote_id?: string | null
          booking_reference: string
          company_id: string
          created_at?: string
          created_by?: string | null
          customer_id?: string | null
          departure_date?: string | null
          destination: string
          id?: string
          return_date?: string | null
          selling_price_inr?: number
          status?: string
          travellers?: number
          updated_at?: string
        }
        Update: {
          accepted_quote_id?: string | null
          booking_reference?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          customer_id?: string | null
          departure_date?: string | null
          destination?: string
          id?: string
          return_date?: string | null
          selling_price_inr?: number
          status?: string
          travellers?: number
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "bookings_accepted_quote_id_fkey"
            columns: ["accepted_quote_id"]
            isOneToOne: false
            referencedRelation: "quotes"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "bookings_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "bookings_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id"]
          },
        ]
      }
      branches: {
        Row: {
          address_line: string | null
          city: string | null
          code: string | null
          company_id: string
          country: string
          created_at: string
          id: string
          is_active: boolean
          name: string
          state: string | null
          updated_at: string
        }
        Insert: {
          address_line?: string | null
          city?: string | null
          code?: string | null
          company_id: string
          country?: string
          created_at?: string
          id?: string
          is_active?: boolean
          name: string
          state?: string | null
          updated_at?: string
        }
        Update: {
          address_line?: string | null
          city?: string | null
          code?: string | null
          company_id?: string
          country?: string
          created_at?: string
          id?: string
          is_active?: boolean
          name?: string
          state?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "branches_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      chart_of_accounts: {
        Row: {
          account_code: string
          account_name: string
          account_type: string
          company_id: string
          created_at: string
          id: string
          is_active: boolean
          normal_balance: string
        }
        Insert: {
          account_code: string
          account_name: string
          account_type: string
          company_id: string
          created_at?: string
          id?: string
          is_active?: boolean
          normal_balance: string
        }
        Update: {
          account_code?: string
          account_name?: string
          account_type?: string
          company_id?: string
          created_at?: string
          id?: string
          is_active?: boolean
          normal_balance?: string
        }
        Relationships: [
          {
            foreignKeyName: "chart_of_accounts_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      companies: {
        Row: {
          address_line: string | null
          base_currency: string
          city: string | null
          country: string
          created_at: string
          display_name: string
          email: string | null
          id: string
          is_active: boolean
          legal_name: string
          phone_primary: string | null
          phone_secondary: string | null
          slug: string
          state: string | null
          timezone: string
          updated_at: string
          website_url: string | null
        }
        Insert: {
          address_line?: string | null
          base_currency?: string
          city?: string | null
          country?: string
          created_at?: string
          display_name: string
          email?: string | null
          id?: string
          is_active?: boolean
          legal_name: string
          phone_primary?: string | null
          phone_secondary?: string | null
          slug: string
          state?: string | null
          timezone?: string
          updated_at?: string
          website_url?: string | null
        }
        Update: {
          address_line?: string | null
          base_currency?: string
          city?: string | null
          country?: string
          created_at?: string
          display_name?: string
          email?: string | null
          id?: string
          is_active?: boolean
          legal_name?: string
          phone_primary?: string | null
          phone_secondary?: string | null
          slug?: string
          state?: string | null
          timezone?: string
          updated_at?: string
          website_url?: string | null
        }
        Relationships: []
      }
      customers: {
        Row: {
          city: string | null
          company_id: string
          country: string
          created_at: string
          created_by: string | null
          email: string | null
          full_name: string
          id: string
          notes: string | null
          phone: string | null
          preferences: Json
          updated_at: string
        }
        Insert: {
          city?: string | null
          company_id: string
          country?: string
          created_at?: string
          created_by?: string | null
          email?: string | null
          full_name: string
          id?: string
          notes?: string | null
          phone?: string | null
          preferences?: Json
          updated_at?: string
        }
        Update: {
          city?: string | null
          company_id?: string
          country?: string
          created_at?: string
          created_by?: string | null
          email?: string | null
          full_name?: string
          id?: string
          notes?: string | null
          phone?: string | null
          preferences?: Json
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "customers_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      documents: {
        Row: {
          booking_id: string | null
          company_id: string
          created_at: string
          customer_id: string | null
          file_name: string
          file_size_bytes: number | null
          financial_transaction_id: string | null
          id: string
          lead_id: string | null
          mime_type: string | null
          quote_id: string | null
          sensitivity: string
          storage_path: string
          supplier_id: string | null
          uploaded_by: string | null
        }
        Insert: {
          booking_id?: string | null
          company_id: string
          created_at?: string
          customer_id?: string | null
          file_name: string
          file_size_bytes?: number | null
          financial_transaction_id?: string | null
          id?: string
          lead_id?: string | null
          mime_type?: string | null
          quote_id?: string | null
          sensitivity?: string
          storage_path: string
          supplier_id?: string | null
          uploaded_by?: string | null
        }
        Update: {
          booking_id?: string | null
          company_id?: string
          created_at?: string
          customer_id?: string | null
          file_name?: string
          file_size_bytes?: number | null
          financial_transaction_id?: string | null
          id?: string
          lead_id?: string | null
          mime_type?: string | null
          quote_id?: string | null
          sensitivity?: string
          storage_path?: string
          supplier_id?: string | null
          uploaded_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "documents_booking_id_fkey"
            columns: ["booking_id"]
            isOneToOne: false
            referencedRelation: "bookings"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "documents_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "documents_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "documents_financial_transaction_id_fkey"
            columns: ["financial_transaction_id"]
            isOneToOne: false
            referencedRelation: "financial_transactions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "documents_lead_id_fkey"
            columns: ["lead_id"]
            isOneToOne: false
            referencedRelation: "leads"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "documents_quote_id_fkey"
            columns: ["quote_id"]
            isOneToOne: false
            referencedRelation: "quotes"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "documents_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      exchange_rates: {
        Row: {
          company_id: string
          created_at: string
          currency: string
          id: string
          rate_date: string
          rate_to_inr: number
          source: string
        }
        Insert: {
          company_id: string
          created_at?: string
          currency: string
          id?: string
          rate_date: string
          rate_to_inr: number
          source: string
        }
        Update: {
          company_id?: string
          created_at?: string
          currency?: string
          id?: string
          rate_date?: string
          rate_to_inr?: number
          source?: string
        }
        Relationships: [
          {
            foreignKeyName: "exchange_rates_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      financial_transactions: {
        Row: {
          amount_inr: number
          approved_at: string | null
          approved_by: string | null
          booking_id: string | null
          company_id: string
          created_at: string
          description: string
          fx_rate_date: string
          fx_to_inr: number
          id: string
          original_amount: number
          original_currency: string
          prepared_by: string | null
          status: string
          transaction_type: string
        }
        Insert: {
          amount_inr: number
          approved_at?: string | null
          approved_by?: string | null
          booking_id?: string | null
          company_id: string
          created_at?: string
          description: string
          fx_rate_date: string
          fx_to_inr: number
          id?: string
          original_amount: number
          original_currency: string
          prepared_by?: string | null
          status?: string
          transaction_type: string
        }
        Update: {
          amount_inr?: number
          approved_at?: string | null
          approved_by?: string | null
          booking_id?: string | null
          company_id?: string
          created_at?: string
          description?: string
          fx_rate_date?: string
          fx_to_inr?: number
          id?: string
          original_amount?: number
          original_currency?: string
          prepared_by?: string | null
          status?: string
          transaction_type?: string
        }
        Relationships: [
          {
            foreignKeyName: "financial_transactions_booking_id_fkey"
            columns: ["booking_id"]
            isOneToOne: false
            referencedRelation: "bookings"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "financial_transactions_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      itineraries: {
        Row: {
          booking_id: string | null
          company_id: string
          created_at: string
          created_by: string | null
          destination: string
          end_date: string | null
          id: string
          quote_id: string | null
          start_date: string | null
          status: string
          title: string
          version: number
        }
        Insert: {
          booking_id?: string | null
          company_id: string
          created_at?: string
          created_by?: string | null
          destination: string
          end_date?: string | null
          id?: string
          quote_id?: string | null
          start_date?: string | null
          status?: string
          title: string
          version?: number
        }
        Update: {
          booking_id?: string | null
          company_id?: string
          created_at?: string
          created_by?: string | null
          destination?: string
          end_date?: string | null
          id?: string
          quote_id?: string | null
          start_date?: string | null
          status?: string
          title?: string
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "itineraries_booking_id_fkey"
            columns: ["booking_id"]
            isOneToOne: false
            referencedRelation: "bookings"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "itineraries_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "itineraries_quote_id_fkey"
            columns: ["quote_id"]
            isOneToOne: false
            referencedRelation: "quotes"
            referencedColumns: ["id"]
          },
        ]
      }
      itinerary_days: {
        Row: {
          day_date: string | null
          day_number: number
          description: string | null
          id: string
          itinerary_id: string
          title: string | null
        }
        Insert: {
          day_date?: string | null
          day_number: number
          description?: string | null
          id?: string
          itinerary_id: string
          title?: string | null
        }
        Update: {
          day_date?: string | null
          day_number?: number
          description?: string | null
          id?: string
          itinerary_id?: string
          title?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "itinerary_days_itinerary_id_fkey"
            columns: ["itinerary_id"]
            isOneToOne: false
            referencedRelation: "itineraries"
            referencedColumns: ["id"]
          },
        ]
      }
      journal_entries: {
        Row: {
          company_id: string
          created_at: string
          description: string
          entry_date: string
          financial_transaction_id: string
          id: string
          posted_at: string
          posted_by: string
          reversal_of: string | null
        }
        Insert: {
          company_id: string
          created_at?: string
          description: string
          entry_date?: string
          financial_transaction_id: string
          id?: string
          posted_at?: string
          posted_by: string
          reversal_of?: string | null
        }
        Update: {
          company_id?: string
          created_at?: string
          description?: string
          entry_date?: string
          financial_transaction_id?: string
          id?: string
          posted_at?: string
          posted_by?: string
          reversal_of?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "journal_entries_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "journal_entries_financial_transaction_id_fkey"
            columns: ["financial_transaction_id"]
            isOneToOne: false
            referencedRelation: "financial_transactions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "journal_entries_reversal_of_fkey"
            columns: ["reversal_of"]
            isOneToOne: false
            referencedRelation: "journal_entries"
            referencedColumns: ["id"]
          },
        ]
      }
      journal_lines: {
        Row: {
          account_id: string
          company_id: string
          created_at: string
          credit_inr: number
          debit_inr: number
          id: string
          journal_entry_id: string
          memo: string | null
        }
        Insert: {
          account_id: string
          company_id: string
          created_at?: string
          credit_inr?: number
          debit_inr?: number
          id?: string
          journal_entry_id: string
          memo?: string | null
        }
        Update: {
          account_id?: string
          company_id?: string
          created_at?: string
          credit_inr?: number
          debit_inr?: number
          id?: string
          journal_entry_id?: string
          memo?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "journal_lines_account_id_fkey"
            columns: ["account_id"]
            isOneToOne: false
            referencedRelation: "chart_of_accounts"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "journal_lines_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "journal_lines_journal_entry_id_fkey"
            columns: ["journal_entry_id"]
            isOneToOne: false
            referencedRelation: "journal_entries"
            referencedColumns: ["id"]
          },
        ]
      }
      lead_activities: {
        Row: {
          activity_type: string
          body: string | null
          company_id: string
          created_at: string
          id: string
          lead_id: string
          performed_by: string | null
          summary: string
        }
        Insert: {
          activity_type: string
          body?: string | null
          company_id: string
          created_at?: string
          id?: string
          lead_id: string
          performed_by?: string | null
          summary: string
        }
        Update: {
          activity_type?: string
          body?: string | null
          company_id?: string
          created_at?: string
          id?: string
          lead_id?: string
          performed_by?: string | null
          summary?: string
        }
        Relationships: [
          {
            foreignKeyName: "lead_activities_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "lead_activities_lead_id_fkey"
            columns: ["lead_id"]
            isOneToOne: false
            referencedRelation: "leads"
            referencedColumns: ["id"]
          },
        ]
      }
      leads: {
        Row: {
          assigned_to: string | null
          budget_amount: number | null
          budget_currency: string
          company_id: string
          created_at: string
          created_by: string | null
          customer_id: string | null
          customer_name: string
          destination: string
          email: string | null
          id: string
          lost_reason: string | null
          next_follow_up_at: string | null
          phone: string | null
          source: string | null
          stage: string
          travel_end: string | null
          travel_start: string | null
          travellers: number
          trip_type: string | null
          updated_at: string
        }
        Insert: {
          assigned_to?: string | null
          budget_amount?: number | null
          budget_currency?: string
          company_id: string
          created_at?: string
          created_by?: string | null
          customer_id?: string | null
          customer_name: string
          destination: string
          email?: string | null
          id?: string
          lost_reason?: string | null
          next_follow_up_at?: string | null
          phone?: string | null
          source?: string | null
          stage?: string
          travel_end?: string | null
          travel_start?: string | null
          travellers?: number
          trip_type?: string | null
          updated_at?: string
        }
        Update: {
          assigned_to?: string | null
          budget_amount?: number | null
          budget_currency?: string
          company_id?: string
          created_at?: string
          created_by?: string | null
          customer_id?: string | null
          customer_name?: string
          destination?: string
          email?: string | null
          id?: string
          lost_reason?: string | null
          next_follow_up_at?: string | null
          phone?: string | null
          source?: string | null
          stage?: string
          travel_end?: string | null
          travel_start?: string | null
          travellers?: number
          trip_type?: string | null
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "leads_assigned_to_fkey"
            columns: ["assigned_to"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "leads_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "leads_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id"]
          },
        ]
      }
      permissions: {
        Row: {
          code: string
          created_at: string
          description: string
          id: string
          module: string
        }
        Insert: {
          code: string
          created_at?: string
          description: string
          id?: string
          module: string
        }
        Update: {
          code?: string
          created_at?: string
          description?: string
          id?: string
          module?: string
        }
        Relationships: []
      }
      quote_items: {
        Row: {
          currency: string
          description: string
          fx_to_inr: number
          id: string
          item_type: string
          line_total_inr: number
          quantity: number
          quote_id: string
          sort_order: number
          unit_cost: number
        }
        Insert: {
          currency?: string
          description: string
          fx_to_inr?: number
          id?: string
          item_type: string
          line_total_inr?: number
          quantity?: number
          quote_id: string
          sort_order?: number
          unit_cost?: number
        }
        Update: {
          currency?: string
          description?: string
          fx_to_inr?: number
          id?: string
          item_type?: string
          line_total_inr?: number
          quantity?: number
          quote_id?: string
          sort_order?: number
          unit_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "quote_items_quote_id_fkey"
            columns: ["quote_id"]
            isOneToOne: false
            referencedRelation: "quotes"
            referencedColumns: ["id"]
          },
        ]
      }
      quotes: {
        Row: {
          accepted_at: string | null
          company_id: string
          cost_inr: number
          created_at: string
          created_by: string | null
          currency: string
          customer_id: string | null
          fx_to_inr: number
          gross_margin_pct: number
          id: string
          lead_id: string | null
          quote_number: string
          selling_price_inr: number
          sent_at: string | null
          status: string
          supplier_cost: number
          valid_until: string | null
          version: number
        }
        Insert: {
          accepted_at?: string | null
          company_id: string
          cost_inr?: number
          created_at?: string
          created_by?: string | null
          currency?: string
          customer_id?: string | null
          fx_to_inr?: number
          gross_margin_pct?: number
          id?: string
          lead_id?: string | null
          quote_number: string
          selling_price_inr?: number
          sent_at?: string | null
          status?: string
          supplier_cost?: number
          valid_until?: string | null
          version?: number
        }
        Update: {
          accepted_at?: string | null
          company_id?: string
          cost_inr?: number
          created_at?: string
          created_by?: string | null
          currency?: string
          customer_id?: string | null
          fx_to_inr?: number
          gross_margin_pct?: number
          id?: string
          lead_id?: string | null
          quote_number?: string
          selling_price_inr?: number
          sent_at?: string | null
          status?: string
          supplier_cost?: number
          valid_until?: string | null
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "quotes_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "quotes_customer_id_fkey"
            columns: ["customer_id"]
            isOneToOne: false
            referencedRelation: "customers"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "quotes_lead_id_fkey"
            columns: ["lead_id"]
            isOneToOne: false
            referencedRelation: "leads"
            referencedColumns: ["id"]
          },
        ]
      }
      role_permissions: {
        Row: {
          granted_at: string
          permission_id: string
          role_id: string
        }
        Insert: {
          granted_at?: string
          permission_id: string
          role_id: string
        }
        Update: {
          granted_at?: string
          permission_id?: string
          role_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "role_permissions_permission_id_fkey"
            columns: ["permission_id"]
            isOneToOne: false
            referencedRelation: "permissions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "role_permissions_role_id_fkey"
            columns: ["role_id"]
            isOneToOne: false
            referencedRelation: "roles"
            referencedColumns: ["id"]
          },
        ]
      }
      roles: {
        Row: {
          code: string
          company_id: string | null
          created_at: string
          description: string | null
          id: string
          is_system: boolean
          name: string
        }
        Insert: {
          code: string
          company_id?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_system?: boolean
          name: string
        }
        Update: {
          code?: string
          company_id?: string | null
          created_at?: string
          description?: string | null
          id?: string
          is_system?: boolean
          name?: string
        }
        Relationships: [
          {
            foreignKeyName: "roles_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      staff_profiles: {
        Row: {
          branch_id: string | null
          company_id: string
          created_at: string
          employee_code: string | null
          employment_status: string
          full_name: string
          id: string
          job_title: string | null
          joined_on: string | null
          last_seen_at: string | null
          manager_id: string | null
          updated_at: string
          work_email: string | null
          work_phone: string | null
        }
        Insert: {
          branch_id?: string | null
          company_id: string
          created_at?: string
          employee_code?: string | null
          employment_status?: string
          full_name: string
          id: string
          job_title?: string | null
          joined_on?: string | null
          last_seen_at?: string | null
          manager_id?: string | null
          updated_at?: string
          work_email?: string | null
          work_phone?: string | null
        }
        Update: {
          branch_id?: string | null
          company_id?: string
          created_at?: string
          employee_code?: string | null
          employment_status?: string
          full_name?: string
          id?: string
          job_title?: string | null
          joined_on?: string | null
          last_seen_at?: string | null
          manager_id?: string | null
          updated_at?: string
          work_email?: string | null
          work_phone?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "staff_profiles_branch_id_fkey"
            columns: ["branch_id"]
            isOneToOne: false
            referencedRelation: "branches"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "staff_profiles_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "staff_profiles_manager_id_fkey"
            columns: ["manager_id"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      supplier_contacts: {
        Row: {
          email: string | null
          full_name: string
          id: string
          is_primary: boolean
          job_title: string | null
          phone: string | null
          supplier_id: string
        }
        Insert: {
          email?: string | null
          full_name: string
          id?: string
          is_primary?: boolean
          job_title?: string | null
          phone?: string | null
          supplier_id: string
        }
        Update: {
          email?: string | null
          full_name?: string
          id?: string
          is_primary?: boolean
          job_title?: string | null
          phone?: string | null
          supplier_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "supplier_contacts_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      suppliers: {
        Row: {
          city: string | null
          company_id: string
          country: string | null
          created_at: string
          created_by: string | null
          email: string | null
          id: string
          internal_rating: number | null
          legal_name: string
          notes: string | null
          payment_terms: string | null
          phone: string | null
          services: string[]
          status: string
          supplier_type: string
          trading_name: string | null
          updated_at: string
          website: string | null
        }
        Insert: {
          city?: string | null
          company_id: string
          country?: string | null
          created_at?: string
          created_by?: string | null
          email?: string | null
          id?: string
          internal_rating?: number | null
          legal_name: string
          notes?: string | null
          payment_terms?: string | null
          phone?: string | null
          services?: string[]
          status?: string
          supplier_type?: string
          trading_name?: string | null
          updated_at?: string
          website?: string | null
        }
        Update: {
          city?: string | null
          company_id?: string
          country?: string | null
          created_at?: string
          created_by?: string | null
          email?: string | null
          id?: string
          internal_rating?: number | null
          legal_name?: string
          notes?: string | null
          payment_terms?: string | null
          phone?: string | null
          services?: string[]
          status?: string
          supplier_type?: string
          trading_name?: string | null
          updated_at?: string
          website?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "suppliers_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      tasks: {
        Row: {
          assigned_to: string | null
          company_id: string
          completed_at: string | null
          created_at: string
          created_by: string | null
          department: string | null
          description: string | null
          due_at: string | null
          id: string
          status: string
          title: string
        }
        Insert: {
          assigned_to?: string | null
          company_id: string
          completed_at?: string | null
          created_at?: string
          created_by?: string | null
          department?: string | null
          description?: string | null
          due_at?: string | null
          id?: string
          status?: string
          title: string
        }
        Update: {
          assigned_to?: string | null
          company_id?: string
          completed_at?: string | null
          created_at?: string
          created_by?: string | null
          department?: string | null
          description?: string | null
          due_at?: string | null
          id?: string
          status?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "tasks_assigned_to_fkey"
            columns: ["assigned_to"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "tasks_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
        ]
      }
      team_members: {
        Row: {
          added_at: string
          added_by: string | null
          company_id: string
          id: string
          team_id: string
          user_id: string
        }
        Insert: {
          added_at?: string
          added_by?: string | null
          company_id: string
          id?: string
          team_id: string
          user_id: string
        }
        Update: {
          added_at?: string
          added_by?: string | null
          company_id?: string
          id?: string
          team_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "team_members_added_by_fkey"
            columns: ["added_by"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "team_members_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "team_members_team_id_fkey"
            columns: ["team_id"]
            isOneToOne: false
            referencedRelation: "teams"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "team_members_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      teams: {
        Row: {
          company_id: string
          created_at: string
          description: string | null
          id: string
          is_active: boolean
          manager_id: string | null
          name: string
          updated_at: string
        }
        Insert: {
          company_id: string
          created_at?: string
          description?: string | null
          id?: string
          is_active?: boolean
          manager_id?: string | null
          name: string
          updated_at?: string
        }
        Update: {
          company_id?: string
          created_at?: string
          description?: string | null
          id?: string
          is_active?: boolean
          manager_id?: string | null
          name?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "teams_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "teams_manager_id_fkey"
            columns: ["manager_id"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      user_roles: {
        Row: {
          assigned_at: string
          assigned_by: string | null
          company_id: string
          id: string
          role_id: string
          user_id: string
        }
        Insert: {
          assigned_at?: string
          assigned_by?: string | null
          company_id: string
          id?: string
          role_id: string
          user_id: string
        }
        Update: {
          assigned_at?: string
          assigned_by?: string | null
          company_id?: string
          id?: string
          role_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_roles_assigned_by_fkey"
            columns: ["assigned_by"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_roles_company_id_fkey"
            columns: ["company_id"]
            isOneToOne: false
            referencedRelation: "companies"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_roles_role_id_fkey"
            columns: ["role_id"]
            isOneToOne: false
            referencedRelation: "roles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_roles_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "staff_profiles"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      post_financial_transaction: {
        Args: {
          p_credit_account_code: string
          p_debit_account_code: string
          p_transaction_id: string
        }
        Returns: string
      }
      reverse_journal_entry: {
        Args: { p_entry_id: string; p_reason: string }
        Returns: string
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
