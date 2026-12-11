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
      analytics_history: {
        Row: {
          acquisition_cost: number
          category_name: string | null
          data_type: string
          id: string
          inventory_balance: number
          operating_expense: number
          product_id: string | null
          record_date: string
          returns_amount: number
          revenue: number
          supplier_name: string | null
          units_sold: number
          warehouse_name: string | null
        }
        ComputedFields: never
        Insert: {
          acquisition_cost?: number
          category_name?: string | null
          data_type?: string
          id?: string
          inventory_balance?: number
          operating_expense?: number
          product_id?: string | null
          record_date: string
          returns_amount?: number
          revenue?: number
          supplier_name?: string | null
          units_sold?: number
          warehouse_name?: string | null
        }
        Update: {
          acquisition_cost?: number
          category_name?: string | null
          data_type?: string
          id?: string
          inventory_balance?: number
          operating_expense?: number
          product_id?: string | null
          record_date?: string
          returns_amount?: number
          revenue?: number
          supplier_name?: string | null
          units_sold?: number
          warehouse_name?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "analytics_history_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
        ]
      }
      audit_logs: {
        Row: {
          action: string
          created_at: string
          details: NonNullable<Json>
          entity_id: string | null
          entity_type: string | null
          id: string
          user_id: string | null
        }
        ComputedFields: never
        Insert: {
          action: string
          created_at?: string
          details?: NonNullable<Json>
          entity_id?: string | null
          entity_type?: string | null
          id?: string
          user_id?: string | null
        }
        Update: {
          action?: string
          created_at?: string
          details?: NonNullable<Json>
          entity_id?: string | null
          entity_type?: string | null
          id?: string
          user_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "audit_logs_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      author_applications: {
        Row: {
          admin_note: string | null
          bio: string
          created_at: string
          id: string
          pen_name: string
          portfolio_url: string | null
          reviewed_at: string | null
          reviewed_by: string | null
          sample_work_url: string | null
          status: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          admin_note?: string | null
          bio: string
          created_at?: string
          id?: string
          pen_name: string
          portfolio_url?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          sample_work_url?: string | null
          status?: string
          user_id: string
        }
        Update: {
          admin_note?: string | null
          bio?: string
          created_at?: string
          id?: string
          pen_name?: string
          portfolio_url?: string | null
          reviewed_at?: string | null
          reviewed_by?: string | null
          sample_work_url?: string | null
          status?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "author_applications_reviewed_by_fkey"
            columns: ["reviewed_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "author_applications_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: true
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      bi_sales_facts: {
        Row: {
          acquisition_cost: number
          category_name: string
          created_at: string
          data_class: string
          fact_date: string
          id: string
          operating_expense: number
          product_id: string | null
          returns_amount: number
          revenue: number
          source_note: string | null
          source_order_item_id: string | null
          supplier_id: string | null
          units_sold: number
          variant_id: string | null
          warehouse_id: string | null
        }
        ComputedFields: never
        Insert: {
          acquisition_cost?: number
          category_name?: string
          created_at?: string
          data_class?: string
          fact_date: string
          id?: string
          operating_expense?: number
          product_id?: string | null
          returns_amount?: number
          revenue?: number
          source_note?: string | null
          source_order_item_id?: string | null
          supplier_id?: string | null
          units_sold?: number
          variant_id?: string | null
          warehouse_id?: string | null
        }
        Update: {
          acquisition_cost?: number
          category_name?: string
          created_at?: string
          data_class?: string
          fact_date?: string
          id?: string
          operating_expense?: number
          product_id?: string | null
          returns_amount?: number
          revenue?: number
          source_note?: string | null
          source_order_item_id?: string | null
          supplier_id?: string | null
          units_sold?: number
          variant_id?: string | null
          warehouse_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "bi_sales_facts_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "bi_sales_facts_source_order_item_id_fkey"
            columns: ["source_order_item_id"]
            isOneToOne: true
            referencedRelation: "order_items"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "bi_sales_facts_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "bi_sales_facts_variant_id_fkey"
            columns: ["variant_id"]
            isOneToOne: false
            referencedRelation: "product_variants"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "bi_sales_facts_warehouse_id_fkey"
            columns: ["warehouse_id"]
            isOneToOne: false
            referencedRelation: "warehouses"
            referencedColumns: ["id"]
          },
        ]
      }
      cart_items: {
        Row: {
          created_at: string
          edition: string
          id: string
          product_id: string
          quantity: number
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          edition?: string
          id?: string
          product_id: string
          quantity?: number
          updated_at?: string
          user_id: string
        }
        Update: {
          created_at?: string
          edition?: string
          id?: string
          product_id?: string
          quantity?: number
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "cart_items_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "cart_items_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      categories: {
        Row: {
          created_at: string
          description: string | null
          id: string
          name: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          description?: string | null
          id?: string
          name: string
        }
        Update: {
          created_at?: string
          description?: string | null
          id?: string
          name?: string
        }
        Relationships: []
      }
      chapter_pages: {
        Row: {
          chapter_id: string
          created_at: string
          id: string
          image_path: string
          page_number: number
        }
        ComputedFields: never
        Insert: {
          chapter_id: string
          created_at?: string
          id?: string
          image_path: string
          page_number: number
        }
        Update: {
          chapter_id?: string
          created_at?: string
          id?: string
          image_path?: string
          page_number?: number
        }
        Relationships: [
          {
            foreignKeyName: "chapter_pages_chapter_id_fkey"
            columns: ["chapter_id"]
            isOneToOne: false
            referencedRelation: "chapters"
            referencedColumns: ["id"]
          },
        ]
      }
      chapters: {
        Row: {
          access_type: string
          chapter_number: number
          created_at: string
          id: string
          price: number
          release_at: string | null
          review_note: string | null
          series_id: string
          status: string
          synopsis: string | null
          title: string
        }
        ComputedFields: never
        Insert: {
          access_type?: string
          chapter_number: number
          created_at?: string
          id?: string
          price?: number
          release_at?: string | null
          review_note?: string | null
          series_id: string
          status?: string
          synopsis?: string | null
          title: string
        }
        Update: {
          access_type?: string
          chapter_number?: number
          created_at?: string
          id?: string
          price?: number
          release_at?: string | null
          review_note?: string | null
          series_id?: string
          status?: string
          synopsis?: string | null
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "chapters_series_id_fkey"
            columns: ["series_id"]
            isOneToOne: false
            referencedRelation: "manga_series"
            referencedColumns: ["id"]
          },
        ]
      }
      inventory_movements: {
        Row: {
          created_at: string
          created_by: string | null
          id: string
          movement_type: string
          note: string | null
          product_id: string
          quantity_change: number
          reference: string | null
          unit_cost: number
          warehouse_id: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          created_by?: string | null
          id?: string
          movement_type: string
          note?: string | null
          product_id: string
          quantity_change: number
          reference?: string | null
          unit_cost?: number
          warehouse_id?: string | null
        }
        Update: {
          created_at?: string
          created_by?: string | null
          id?: string
          movement_type?: string
          note?: string | null
          product_id?: string
          quantity_change?: number
          reference?: string | null
          unit_cost?: number
          warehouse_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "inventory_movements_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "inventory_movements_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "inventory_movements_warehouse_id_fkey"
            columns: ["warehouse_id"]
            isOneToOne: false
            referencedRelation: "warehouses"
            referencedColumns: ["id"]
          },
        ]
      }
      manga_series: {
        Row: {
          approved_at: string | null
          approved_by: string | null
          cover_path: string | null
          created_at: string
          creator_id: string
          genre: string | null
          id: string
          publication_status: string
          release_schedule: string | null
          review_note: string | null
          slug: string
          story_type: string
          synopsis: string | null
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          approved_at?: string | null
          approved_by?: string | null
          cover_path?: string | null
          created_at?: string
          creator_id: string
          genre?: string | null
          id?: string
          publication_status?: string
          release_schedule?: string | null
          review_note?: string | null
          slug: string
          story_type?: string
          synopsis?: string | null
          title: string
          updated_at?: string
        }
        Update: {
          approved_at?: string | null
          approved_by?: string | null
          cover_path?: string | null
          created_at?: string
          creator_id?: string
          genre?: string | null
          id?: string
          publication_status?: string
          release_schedule?: string | null
          review_note?: string | null
          slug?: string
          story_type?: string
          synopsis?: string | null
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "manga_series_approved_by_fkey"
            columns: ["approved_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "manga_series_creator_id_fkey"
            columns: ["creator_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      novel_chapter_content: {
        Row: {
          body: string
          novel_chapter_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          body: string
          novel_chapter_id: string
          updated_at?: string
        }
        Update: {
          body?: string
          novel_chapter_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "novel_chapter_content_novel_chapter_id_fkey"
            columns: ["novel_chapter_id"]
            isOneToOne: true
            referencedRelation: "novel_chapters"
            referencedColumns: ["id"]
          },
        ]
      }
      novel_chapters: {
        Row: {
          access_type: string
          chapter_number: number
          created_at: string
          id: string
          price: number
          review_note: string | null
          series_id: string
          status: string
          title: string
        }
        ComputedFields: never
        Insert: {
          access_type?: string
          chapter_number: number
          created_at?: string
          id?: string
          price?: number
          review_note?: string | null
          series_id: string
          status?: string
          title: string
        }
        Update: {
          access_type?: string
          chapter_number?: number
          created_at?: string
          id?: string
          price?: number
          review_note?: string | null
          series_id?: string
          status?: string
          title?: string
        }
        Relationships: [
          {
            foreignKeyName: "novel_chapters_series_id_fkey"
            columns: ["series_id"]
            isOneToOne: false
            referencedRelation: "manga_series"
            referencedColumns: ["id"]
          },
        ]
      }
      novel_library: {
        Row: {
          granted_at: string
          id: string
          novel_chapter_id: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          granted_at?: string
          id?: string
          novel_chapter_id: string
          user_id: string
        }
        Update: {
          granted_at?: string
          id?: string
          novel_chapter_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "novel_library_novel_chapter_id_fkey"
            columns: ["novel_chapter_id"]
            isOneToOne: false
            referencedRelation: "novel_chapters"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "novel_library_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      operating_expenses: {
        Row: {
          amount: number
          category: string | null
          created_at: string
          created_by: string | null
          expense_date: string
          id: string
          reference: string | null
        }
        ComputedFields: never
        Insert: {
          amount: number
          category?: string | null
          created_at?: string
          created_by?: string | null
          expense_date: string
          id?: string
          reference?: string | null
        }
        Update: {
          amount?: number
          category?: string | null
          created_at?: string
          created_by?: string | null
          expense_date?: string
          id?: string
          reference?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "operating_expenses_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      order_items: {
        Row: {
          created_at: string
          edition: string
          id: string
          order_id: string
          product_id: string
          quantity: number
          title_snapshot: string
          unit_cost: number
          unit_price: number
          variant_id: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          edition?: string
          id?: string
          order_id: string
          product_id: string
          quantity: number
          title_snapshot: string
          unit_cost?: number
          unit_price: number
          variant_id?: string | null
        }
        Update: {
          created_at?: string
          edition?: string
          id?: string
          order_id?: string
          product_id?: string
          quantity?: number
          title_snapshot?: string
          unit_cost?: number
          unit_price?: number
          variant_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "order_items_order_id_fkey"
            columns: ["order_id"]
            isOneToOne: false
            referencedRelation: "orders"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "order_items_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "order_items_variant_id_fkey"
            columns: ["variant_id"]
            isOneToOne: false
            referencedRelation: "product_variants"
            referencedColumns: ["id"]
          },
        ]
      }
      orders: {
        Row: {
          created_at: string
          currency_code: string
          id: string
          order_number: string
          order_status: string
          payment_method: string | null
          payment_status: string
          phone: string | null
          recipient: string | null
          shipping_address: string | null
          shipping_fee: number
          subtotal: number
          total: number
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          currency_code?: string
          id?: string
          order_number: string
          order_status?: string
          payment_method?: string | null
          payment_status?: string
          phone?: string | null
          recipient?: string | null
          shipping_address?: string | null
          shipping_fee?: number
          subtotal: number
          total: number
          updated_at?: string
          user_id: string
        }
        Update: {
          created_at?: string
          currency_code?: string
          id?: string
          order_number?: string
          order_status?: string
          payment_method?: string | null
          payment_status?: string
          phone?: string | null
          recipient?: string | null
          shipping_address?: string | null
          shipping_fee?: number
          subtotal?: number
          total?: number
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "orders_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      product_chapters: {
        Row: {
          chapter_id: string
          id: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          chapter_id: string
          id?: string
          product_id: string
        }
        Update: {
          chapter_id?: string
          id?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_chapters_chapter_id_fkey"
            columns: ["chapter_id"]
            isOneToOne: false
            referencedRelation: "chapters"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_chapters_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
        ]
      }
      product_digital_assets: {
        Row: {
          created_at: string
          file_path: string
          format: string
          id: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          file_path: string
          format: string
          id?: string
          product_id: string
        }
        Update: {
          created_at?: string
          file_path?: string
          format?: string
          id?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_digital_assets_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
        ]
      }
      product_novel_chapters: {
        Row: {
          id: string
          novel_chapter_id: string
          product_id: string
        }
        ComputedFields: never
        Insert: {
          id?: string
          novel_chapter_id: string
          product_id: string
        }
        Update: {
          id?: string
          novel_chapter_id?: string
          product_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_novel_chapters_novel_chapter_id_fkey"
            columns: ["novel_chapter_id"]
            isOneToOne: false
            referencedRelation: "novel_chapters"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_novel_chapters_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
        ]
      }
      product_variants: {
        Row: {
          created_at: string
          id: string
          price: number
          product_id: string
          sku: string | null
          stock: number
          variant_name: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          price: number
          product_id: string
          sku?: string | null
          stock?: number
          variant_name: string
        }
        Update: {
          created_at?: string
          id?: string
          price?: number
          product_id?: string
          sku?: string | null
          stock?: number
          variant_name?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_variants_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
        ]
      }
      products: {
        Row: {
          acquisition_cost: number
          author: string | null
          category_id: string | null
          cover_path: string | null
          created_at: string
          creator_user_id: string | null
          currency_code: string
          digital_file_path: string | null
          digital_format: string | null
          digital_price: number
          format: string
          genre: string | null
          id: string
          price: number
          product_review_note: string | null
          product_review_status: string | null
          publisher: string | null
          sku: string | null
          slug: string | null
          source_series_id: string | null
          status: string
          stock: number
          synopsis: string | null
          title: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          acquisition_cost?: number
          author?: string | null
          category_id?: string | null
          cover_path?: string | null
          created_at?: string
          creator_user_id?: string | null
          currency_code?: string
          digital_file_path?: string | null
          digital_format?: string | null
          digital_price?: number
          format?: string
          genre?: string | null
          id?: string
          price?: number
          product_review_note?: string | null
          product_review_status?: string | null
          publisher?: string | null
          sku?: string | null
          slug?: string | null
          source_series_id?: string | null
          status?: string
          stock?: number
          synopsis?: string | null
          title: string
          updated_at?: string
        }
        Update: {
          acquisition_cost?: number
          author?: string | null
          category_id?: string | null
          cover_path?: string | null
          created_at?: string
          creator_user_id?: string | null
          currency_code?: string
          digital_file_path?: string | null
          digital_format?: string | null
          digital_price?: number
          format?: string
          genre?: string | null
          id?: string
          price?: number
          product_review_note?: string | null
          product_review_status?: string | null
          publisher?: string | null
          sku?: string | null
          slug?: string | null
          source_series_id?: string | null
          status?: string
          stock?: number
          synopsis?: string | null
          title?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "products_category_id_fkey"
            columns: ["category_id"]
            isOneToOne: false
            referencedRelation: "categories"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "products_creator_user_id_fkey"
            columns: ["creator_user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "products_source_series_id_fkey"
            columns: ["source_series_id"]
            isOneToOne: false
            referencedRelation: "manga_series"
            referencedColumns: ["id"]
          },
        ]
      }
      profiles: {
        Row: {
          avatar_path: string | null
          bio: string | null
          created_at: string
          display_name: string
          email: string | null
          id: string
          role: Database["public"]["Enums"]["app_role"]
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          avatar_path?: string | null
          bio?: string | null
          created_at?: string
          display_name: string
          email?: string | null
          id: string
          role?: Database["public"]["Enums"]["app_role"]
          status?: string
          updated_at?: string
        }
        Update: {
          avatar_path?: string | null
          bio?: string | null
          created_at?: string
          display_name?: string
          email?: string | null
          id?: string
          role?: Database["public"]["Enums"]["app_role"]
          status?: string
          updated_at?: string
        }
        Relationships: []
      }
      purchase_order_items: {
        Row: {
          id: string
          product_id: string
          purchase_order_id: string
          quantity: number
          received_quantity: number
          unit_cost: number
        }
        ComputedFields: never
        Insert: {
          id?: string
          product_id: string
          purchase_order_id: string
          quantity: number
          received_quantity?: number
          unit_cost: number
        }
        Update: {
          id?: string
          product_id?: string
          purchase_order_id?: string
          quantity?: number
          received_quantity?: number
          unit_cost?: number
        }
        Relationships: [
          {
            foreignKeyName: "purchase_order_items_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "purchase_order_items_purchase_order_id_fkey"
            columns: ["purchase_order_id"]
            isOneToOne: false
            referencedRelation: "purchase_orders"
            referencedColumns: ["id"]
          },
        ]
      }
      purchase_orders: {
        Row: {
          created_at: string
          created_by: string | null
          expected_date: string | null
          id: string
          notes: string | null
          order_date: string
          po_number: string
          status: string
          supplier_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          created_by?: string | null
          expected_date?: string | null
          id?: string
          notes?: string | null
          order_date?: string
          po_number: string
          status?: string
          supplier_id: string
        }
        Update: {
          created_at?: string
          created_by?: string | null
          expected_date?: string | null
          id?: string
          notes?: string | null
          order_date?: string
          po_number?: string
          status?: string
          supplier_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "purchase_orders_created_by_fkey"
            columns: ["created_by"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "purchase_orders_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      refunds: {
        Row: {
          amount: number
          created_at: string
          id: string
          order_item_id: string
          quantity: number
          reason: string | null
          status: string
        }
        ComputedFields: never
        Insert: {
          amount: number
          created_at?: string
          id?: string
          order_item_id: string
          quantity: number
          reason?: string | null
          status?: string
        }
        Update: {
          amount?: number
          created_at?: string
          id?: string
          order_item_id?: string
          quantity?: number
          reason?: string | null
          status?: string
        }
        Relationships: [
          {
            foreignKeyName: "refunds_order_item_id_fkey"
            columns: ["order_item_id"]
            isOneToOne: false
            referencedRelation: "order_items"
            referencedColumns: ["id"]
          },
        ]
      }
      reading_progress: {
        Row: {
          chapter_id: string
          completed: boolean
          id: string
          last_read_at: string
          page_number: number
          series_id: string
          user_id: string
        }
        Insert: {
          chapter_id: string
          completed?: boolean
          id?: string
          last_read_at?: string
          page_number?: number
          series_id: string
          user_id: string
        }
        Update: {
          chapter_id?: string
          completed?: boolean
          id?: string
          last_read_at?: string
          page_number?: number
          series_id?: string
          user_id?: string
        }
        Relationships: []
      }
      series_follows: {
        Row: {
          created_at: string
          id: string
          series_id: string
          user_id: string
        }
        Insert: {
          created_at?: string
          id?: string
          series_id: string
          user_id: string
        }
        Update: {
          created_at?: string
          id?: string
          series_id?: string
          user_id?: string
        }
        Relationships: []
      }
      sales_forecasts: {
        Row: {
          created_at: string
          forecast_month: number
          forecast_year: number
          id: string
          method: string
          product_id: string | null
          projected_revenue: number
          projected_units: number
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          forecast_month: number
          forecast_year: number
          id?: string
          method?: string
          product_id?: string | null
          projected_revenue: number
          projected_units: number
        }
        Update: {
          created_at?: string
          forecast_month?: number
          forecast_year?: number
          id?: string
          method?: string
          product_id?: string | null
          projected_revenue?: number
          projected_units?: number
        }
        Relationships: [
          {
            foreignKeyName: "sales_forecasts_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
        ]
      }
      sales_targets: {
        Row: {
          id: string
          notes: string | null
          status: string
          target_month: number | null
          target_revenue: number
          target_units: number
          target_year: number
        }
        ComputedFields: never
        Insert: {
          id?: string
          notes?: string | null
          status?: string
          target_month?: number | null
          target_revenue?: number
          target_units?: number
          target_year: number
        }
        Update: {
          id?: string
          notes?: string | null
          status?: string
          target_month?: number | null
          target_revenue?: number
          target_units?: number
          target_year?: number
        }
        Relationships: []
      }
      supplier_products: {
        Row: {
          id: string
          is_preferred: boolean
          last_unit_cost: number
          lead_time_days: number
          product_id: string
          supplier_id: string
          supplier_sku: string | null
        }
        ComputedFields: never
        Insert: {
          id?: string
          is_preferred?: boolean
          last_unit_cost?: number
          lead_time_days?: number
          product_id: string
          supplier_id: string
          supplier_sku?: string | null
        }
        Update: {
          id?: string
          is_preferred?: boolean
          last_unit_cost?: number
          lead_time_days?: number
          product_id?: string
          supplier_id?: string
          supplier_sku?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "supplier_products_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "supplier_products_supplier_id_fkey"
            columns: ["supplier_id"]
            isOneToOne: false
            referencedRelation: "suppliers"
            referencedColumns: ["id"]
          },
        ]
      }
      suppliers: {
        Row: {
          address: string | null
          contact_name: string | null
          created_at: string
          email: string | null
          id: string
          name: string
          phone: string | null
          status: string
          terms: string | null
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          address?: string | null
          contact_name?: string | null
          created_at?: string
          email?: string | null
          id?: string
          name: string
          phone?: string | null
          status?: string
          terms?: string | null
          updated_at?: string
        }
        Update: {
          address?: string | null
          contact_name?: string | null
          created_at?: string
          email?: string | null
          id?: string
          name?: string
          phone?: string | null
          status?: string
          terms?: string | null
          updated_at?: string
        }
        Relationships: []
      }
      user_library: {
        Row: {
          chapter_id: string
          granted_at: string
          id: string
          order_item_id: string | null
          user_id: string
        }
        ComputedFields: never
        Insert: {
          chapter_id: string
          granted_at?: string
          id?: string
          order_item_id?: string | null
          user_id: string
        }
        Update: {
          chapter_id?: string
          granted_at?: string
          id?: string
          order_item_id?: string | null
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_library_chapter_id_fkey"
            columns: ["chapter_id"]
            isOneToOne: false
            referencedRelation: "chapters"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_library_order_item_id_fkey"
            columns: ["order_item_id"]
            isOneToOne: false
            referencedRelation: "order_items"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_library_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      warehouse_inventory: {
        Row: {
          id: string
          product_id: string
          quantity_on_hand: number
          reorder_point: number
          updated_at: string
          variant_id: string | null
          warehouse_id: string
        }
        ComputedFields: never
        Insert: {
          id?: string
          product_id: string
          quantity_on_hand?: number
          reorder_point?: number
          updated_at?: string
          variant_id?: string | null
          warehouse_id: string
        }
        Update: {
          id?: string
          product_id?: string
          quantity_on_hand?: number
          reorder_point?: number
          updated_at?: string
          variant_id?: string | null
          warehouse_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "warehouse_inventory_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "warehouse_inventory_variant_id_fkey"
            columns: ["variant_id"]
            isOneToOne: false
            referencedRelation: "product_variants"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "warehouse_inventory_warehouse_id_fkey"
            columns: ["warehouse_id"]
            isOneToOne: false
            referencedRelation: "warehouses"
            referencedColumns: ["id"]
          },
        ]
      }
      warehouses: {
        Row: {
          created_at: string
          id: string
          location: string | null
          name: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          id?: string
          location?: string | null
          name: string
        }
        Update: {
          created_at?: string
          id?: string
          location?: string | null
          name?: string
        }
        Relationships: []
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      [_ in never]: never
    }
    Enums: {
      app_role: "customer" | "author" | "admin"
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
    Enums: {
      app_role: ["customer", "author", "admin"],
    },
  },
} as const
