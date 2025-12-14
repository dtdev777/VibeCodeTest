# Database Schema - Library Management System

## Entity-Relationship Diagram

```mermaid
erDiagram
    auth_users ||--|| user_profiles : "has"
    user_profiles ||--o{ borrow_requests : "creates"
    user_profiles ||--o{ fines : "receives"
    categories ||--o{ books : "categorizes"
    books ||--o{ borrow_requests : "borrowed_in"
    borrow_requests ||--o| return_requests : "has"
    borrow_requests ||--o{ fines : "generates"
    return_requests ||--o{ fines : "generates"
    fine_types ||--o{ fines : "defines"

    auth_users {
        uuid id PK "Supabase managed"
        string email UK "Unique email"
        string encrypted_password "Supabase managed"
        timestamp created_at
        timestamp updated_at
    }

    user_profiles {
        uuid id PK "gen_random_uuid()"
        uuid user_id FK "References auth.users.id"
        string email UK "NOT NULL, unique, email format"
        string name "NOT NULL, max 50 chars"
        string phone "Nullable, phone format"
        string address "Nullable, max 255 chars"
        enum role "reader|librarian|admin"
        enum status "pending|active|disabled"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    categories {
        uuid id PK "gen_random_uuid()"
        string name UK "NOT NULL, max 50 chars, unique"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    books {
        uuid id PK "gen_random_uuid()"
        string title "NOT NULL, max 100 chars"
        string author "NOT NULL, max 100 chars"
        string isbn "Nullable, unique if provided"
        integer publication_year "CHECK: 1900 to current year"
        uuid category_id FK "NOT NULL, references categories"
        text description "NOT NULL, max 255 chars"
        integer total_copies "NOT NULL, CHECK: >= 0"
        integer available_copies "NOT NULL, CHECK: >= 0"
        integer borrowed_copies "NOT NULL, CHECK: >= 0"
        integer lost_copies "NOT NULL, DEFAULT 0, CHECK: >= 0"
        integer damaged_copies "NOT NULL, DEFAULT 0, CHECK: >= 0"
        enum status "available|unavailable"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    borrow_requests {
        uuid id PK "gen_random_uuid()"
        uuid user_id FK "NOT NULL, references user_profiles"
        uuid book_id FK "NOT NULL, references books"
        integer borrow_duration_days "NOT NULL, CHECK: 1-30"
        enum status "pending|approved|rejected|borrowed|returned|overdue"
        timestamp requested_at "DEFAULT now()"
        timestamp approved_at "Nullable"
        timestamp rejected_at "Nullable"
        text rejection_reason "Nullable, max 500 chars"
        timestamp borrowed_at "Nullable"
        timestamp due_date "Nullable"
        timestamp returned_at "Nullable"
        boolean extended "DEFAULT false, max 1 extension"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    return_requests {
        uuid id PK "gen_random_uuid()"
        uuid borrow_request_id FK "NOT NULL, unique, references borrow_requests"
        enum status "pending|confirmed|rejected"
        timestamp requested_at "DEFAULT now()"
        timestamp confirmed_at "Nullable"
        enum book_condition "normal|damaged|lost"
        text notes "Nullable, max 500 chars"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    fine_types {
        uuid id PK "gen_random_uuid()"
        string name "NOT NULL, max 25 chars"
        decimal amount "NOT NULL, CHECK: > 0"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }

    fines {
        uuid id PK "gen_random_uuid()"
        uuid user_id FK "NOT NULL, references user_profiles"
        uuid borrow_request_id FK "NOT NULL, references borrow_requests"
        uuid return_request_id FK "Nullable, references return_requests"
        uuid fine_type_id FK "NOT NULL, references fine_types"
        decimal amount "NOT NULL, CHECK: > 0"
        enum status "unpaid|pending_payment|paid|rejected"
        timestamp fine_date "DEFAULT now()"
        timestamp paid_at "Nullable"
        text rejection_reason "Nullable, max 500 chars"
        timestamp created_at "DEFAULT now()"
        timestamp updated_at "DEFAULT now()"
    }
```

## Table Descriptions

### auth.users
Supabase Auth managed table. Contains email/password authentication data. Referenced via foreign keys in application tables.

**Note:** This table is managed by Supabase and should not be modified directly. Use Supabase Auth APIs.

### user_profiles
Extended user profile information linked to Supabase Auth users. Stores role, status, and personal information.

**Key Relationships:**
- One-to-one with `auth.users` (via `user_id`)
- One-to-many with `borrow_requests`
- One-to-many with `fines`

**Indexes:**
- `user_id` (unique) - Fast lookup by auth user
- `email` (unique) - Fast lookup by email, ensures email uniqueness
- `role` - Filter users by role
- `status` - Filter active/pending/disabled users
- Composite: `(role, status)` - Common query pattern

**Constraints:**
- `user_id` must reference existing `auth.users.id`
- `email` must be unique and valid email format
- `name` cannot be empty, max 50 characters
- `role` must be one of: reader, librarian, admin
- `status` must be one of: pending, active, disabled

### categories
Book categories managed by librarians.

**Key Relationships:**
- One-to-many with `books`

**Indexes:**
- `name` (unique) - Prevent duplicate categories

**Constraints:**
- `name` cannot be empty, max 50 characters, must be unique

### books
Books in the library catalog. Tracks copies by status (available, borrowed, lost, damaged).

**Key Relationships:**
- Many-to-one with `categories`
- One-to-many with `borrow_requests`

**Indexes:**
- `category_id` - Filter books by category
- `title` - Search by title (GIN index for full-text search)
- `author` - Search by author
- `isbn` (unique, partial) - Prevent duplicate ISBNs (only for non-null values)
- `status` - Filter available/unavailable books
- Composite: `(title, author)` - Common search pattern
- Composite: `(category_id, status)` - Filter by category and availability

**Constraints:**
- `title` cannot be empty, max 100 characters
- `author` cannot be empty, max 100 characters
- `description` cannot be empty, max 255 characters
- `publication_year` must be between 1900 and current year
- `total_copies >= 0`
- `available_copies >= 0`
- `borrowed_copies >= 0`
- `lost_copies >= 0`
- `damaged_copies >= 0`
- `total_copies = available_copies + borrowed_copies + lost_copies + damaged_copies`

### borrow_requests
Borrowing requests and loan records. Tracks the complete lifecycle from request to return.

**Key Relationships:**
- Many-to-one with `user_profiles`
- Many-to-one with `books`
- One-to-one with `return_requests`
- One-to-many with `fines`

**Indexes:**
- `user_id` - User's borrowing history
- `book_id` - Book's borrowing history
- `status` - Filter by request status
- `due_date` - Find overdue books
- `requested_at` - Time-based queries
- Composite: `(user_id, status)` - Active loans per user
- Composite: `(book_id, status)` - Active loans per book
- Composite: `(status, due_date)` - Find pending/overdue books

**Constraints:**
- `borrow_duration_days` must be between 1 and 30
- `extended` can only be true once per borrow request
- `rejection_reason` required when status is 'rejected', max 500 characters

### return_requests
Return requests created by readers and confirmed by librarians. One return request per borrow request.

**Key Relationships:**
- One-to-one with `borrow_requests`
- One-to-many with `fines`

**Indexes:**
- `borrow_request_id` (unique) - One return per borrow
- `status` - Filter pending returns
- `requested_at` - Time-based queries

**Constraints:**
- `borrow_request_id` must be unique (one return per borrow)
- `notes` required when `book_condition` is 'damaged' or 'lost', max 500 characters

### fine_types
Fine type configurations managed by admins. Defines fine categories and amounts.

**Key Relationships:**
- One-to-many with `fines`

**Indexes:**
- `name` - Lookup fine types

**Constraints:**
- `name` cannot be empty, max 25 characters
- `amount` must be greater than 0

### fines
Fine records for late returns, damages, or lost books. Multiple fines can be associated with a single return (e.g., late return + damage).

**Key Relationships:**
- Many-to-one with `user_profiles`
- Many-to-one with `borrow_requests`
- Many-to-one with `return_requests` (nullable - fines can be created before return)
- Many-to-one with `fine_types`

**Indexes:**
- `user_id` - User's fines
- `borrow_request_id` - Fines per borrow
- `return_request_id` - Fines per return
- `fine_type_id` - Filter by fine type
- `status` - Filter unpaid/pending/paid fines
- `fine_date` - Time-based queries
- Composite: `(user_id, status)` - Unpaid fines per user
- Composite: `(status, fine_date)` - Time-based fine queries

**Constraints:**
- `amount` must be greater than 0
- `rejection_reason` required when status is 'rejected', max 500 characters

## Relationship Cardinality

| Relationship | Type | Description |
|-------------|------|-------------|
| auth_users → user_profiles | 1:1 | Each auth user has exactly one profile |
| user_profiles → borrow_requests | 1:N | User can have multiple borrow requests |
| user_profiles → fines | 1:N | User can have multiple fines |
| categories → books | 1:N | Category can have multiple books |
| books → borrow_requests | 1:N | Book can be borrowed multiple times |
| borrow_requests → return_requests | 1:1 | Each borrow has exactly one return request |
| borrow_requests → fines | 1:N | Borrow can generate multiple fines (late + damage) |
| return_requests → fines | 1:N | Return can generate multiple fines |
| fine_types → fines | 1:N | Fine type can be used in multiple fines |

## Data Integrity Constraints

### Referential Integrity
- All foreign keys use appropriate CASCADE or RESTRICT rules
- `user_profiles.user_id` → `auth.users.id` (RESTRICT on delete)
- `books.category_id` → `categories.id` (RESTRICT on delete - cannot delete category with books)
- `borrow_requests.user_id` → `user_profiles.id` (CASCADE on delete)
- `borrow_requests.book_id` → `books.id` (RESTRICT on delete - cannot delete book with active borrows)
- `return_requests.borrow_request_id` → `borrow_requests.id` (CASCADE on delete)
- `fines.user_id` → `user_profiles.id` (CASCADE on delete)
- `fines.borrow_request_id` → `borrow_requests.id` (CASCADE on delete)
- `fines.return_request_id` → `return_requests.id` (SET NULL on delete)
- `fines.fine_type_id` → `fine_types.id` (RESTRICT on delete)

### Unique Constraints
- `user_profiles.user_id` - One profile per auth user
- `user_profiles.email` - Unique email addresses
- `categories.name` - Unique category names
- `books.isbn` - Unique ISBNs (nullable, partial unique index)
- `return_requests.borrow_request_id` - One return per borrow

### Check Constraints
- `borrow_requests.borrow_duration_days` between 1 and 30
- `books.total_copies >= 0`
- `books.available_copies >= 0`
- `books.borrowed_copies >= 0`
- `books.lost_copies >= 0`
- `books.damaged_copies >= 0`
- `books.total_copies = available_copies + borrowed_copies + lost_copies + damaged_copies`
- `fine_types.amount > 0`
- `fines.amount > 0`
- `books.publication_year` between 1900 and current year
- `user_profiles.email` must be valid email format (regex validation)
- `user_profiles.name` length between 1 and 50
- `categories.name` length between 1 and 50
- `books.title` length between 1 and 100
- `books.author` length between 1 and 100
- `books.description` length between 1 and 255
- `fine_types.name` length between 1 and 25

## Performance Considerations

1. **Indexes on Foreign Keys:** All FK columns are indexed for join performance
2. **Composite Indexes:** Common query patterns have composite indexes:
   - User's active loans: `(user_id, status)`
   - Book's active loans: `(book_id, status)`
   - User's unpaid fines: `(user_id, status)`
   - Search by category and status: `(category_id, status)`
3. **Status Indexes:** Frequently filtered status columns are indexed
4. **Search Indexes:** Title and author columns indexed for search functionality
5. **Time-based Indexes:** `due_date`, `fine_date`, `requested_at` indexed for time-based queries
6. **Partial Indexes:** ISBN unique index only applies to non-null values

## Row Level Security (RLS) Strategy

All tables will have RLS enabled with policies based on user roles:

- **Readers:** Can view/update their own profile, create borrow requests, view their own borrow history and fines
- **Librarians:** Can view all books, categories, borrow/return requests; can update borrow/return status; can view all fines
- **Admins:** Full access to all tables including user management and fine type management
- **Public:** Can view books and categories (read-only)
