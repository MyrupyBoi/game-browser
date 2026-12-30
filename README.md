# TabletopShelf — Board Game Browser & Subjective Review Platform

**TabletopShelf** is a Ruby on Rails web application for browsing board games and comparing subjective community ratings across multiple gameplay criteria.

## Features

- **Browse & Search Catalog**: Search board games by name, designer, publisher, or description.
- **Multi-Criteria Filtering & Sorting**:
  - Filter by **Category** (`Strategy`, `Family`, `Party`, `Cooperative`, `Deck-Building`, `Abstract`, `Thematic`, `Eurogame`, `Card Game`, `Wargame`)
  - Filter by **Player Count** (e.g., games supporting 2, 4, or 6 players)
  - Filter by **Max Complexity**, **Max Luck**, and **Max Playtime**
  - Sort by **Highest Fun Factor**, **Highest Overall**, **Most Reviewed**, **Lowest/Highest Complexity**, **Lowest Luck**, **Quickest Playtime**, **Name (A–Z)**, or **Newest Added**
- **Subjective Multi-Criteria Ratings (1–5 Scale)**:
  - **Luck** (`1 · Pure Skill` → `5 · Dice & Chance`)
  - **Complexity** (`1 · Light & Easy` → `5 · Heavy Rules`)
  - **Time Consumption** (`1 · Quick Filler` → `5 · Epic Marathon`)
  - **Replayability** (`1 · Samey` → `5 · Endless Variety`)
  - **Player Interaction** (`1 · Solitaire` → `5 · High Conflict/Co-op`)
  - **Fun Factor** (`1 · Dry` → `5 · Absolute Blast`)
  - Optional reviewer name (defaults to `Anonymous Player`) and written review notes
- **Random Game Picker**: Pick a random board game matching your current filters for quick game-night decisions.
- **Catalog Management**: Add new board games, edit game details, and delete games or individual reviews with automatic SQL average recalculation.

## Tech Stack

- **Framework**: Ruby on Rails 7.2
- **Database**: SQLite3 (ActiveRecord)
- **Frontend**: ERB templates, Hotwire (`turbo-rails`, `stimulus-rails`), Importmap, custom responsive CSS
- **Testing**: Minitest (unit & integration tests)

## Database Schema

### `games` Table
Stores board game metadata alongside precomputed SQL average ratings for fast querying and sorting:

| Column | Type | Description |
| --- | --- | --- |
| `name` | `string` | Unique board game title (required) |
| `category` | `string` | Game category (required) |
| `description` | `text` | Overview of theme and mechanics |
| `min_players` / `max_players` | `integer` | Supported player count range |
| `estimated_playtime_minutes` | `integer` | Publisher-estimated playtime in minutes |
| `release_year` | `integer` | Year of release (optional) |
| `designer` / `publisher` | `string` | Credits (optional) |
| `ratings_count` | `integer` | Cached count of associated ratings |
| `avg_luck` | `decimal(4,2)` | Average Luck score (1.00–5.00) |
| `avg_complexity` | `decimal(4,2)` | Average Complexity score (1.00–5.00) |
| `avg_time_consumption` | `decimal(4,2)` | Average Time Consumption score (1.00–5.00) |
| `avg_replayability` | `decimal(4,2)` | Average Replayability score (1.00–5.00) |
| `avg_player_interaction` | `decimal(4,2)` | Average Player Interaction score (1.00–5.00) |
| `avg_fun_factor` | `decimal(4,2)` | Average Fun Factor score (1.00–5.00) |
| `avg_overall` | `decimal(4,2)` | Average of Fun Factor & Replayability |

### `ratings` Table
Stores individual user reviews linked to `games` via `game_id` foreign key:

| Column | Type | Description |
| --- | --- | --- |
| `game_id` | `integer` | Foreign key referencing `games.id` |
| `reviewer_name` | `string` | Reviewer display name (`Anonymous Player` if blank) |
| `luck` | `integer` | Subjective Luck score (1–5) |
| `complexity` | `integer` | Subjective Complexity score (1–5) |
| `time_consumption` | `integer` | Subjective Time Consumption score (1–5) |
| `replayability` | `integer` | Subjective Replayability score (1–5) |
| `player_interaction` | `integer` | Subjective Player Interaction score (1–5) |
| `fun_factor` | `integer` | Subjective Fun Factor score (1–5) |
| `comment` | `text` | Optional written review notes |

Whenever a `Rating` is created or destroyed, `Rating#after_commit` triggers `Game#recalculate_averages!`, which computes SQL `AVG(...)` aggregates and updates the `games` row.

## Getting Started

### Prerequisites

- Ruby (tested with Ruby 4.0.10)
- Bundler
- SQLite3

### Setup & Run Locally

1. Install dependencies:
   ```bash
   bundle install
   ```
2. Create, migrate, and seed the database (includes 10 sample board games and 17 reviews):
   ```bash
   ruby bin/rails db:prepare
   ruby bin/rails db:seed
   ```
3. Start the Rails development server:
   ```bash
   ruby bin/rails server
   ```
4. Open [http://localhost:3000](http://localhost:3000) in your browser.

### Running Tests

Run the full Minitest suite (model validations, SQL average recalculation, filter scopes, and controller integration tests):

```bash
ruby bin/rails test
```

## Project Structure

- `app/models/game.rb` — `Game` model, validations, filter/sort scopes, `RATING_CRITERIA` metadata, and `recalculate_averages!`
- `app/models/rating.rb` — `Rating` model, 1–5 score validations, and `after_commit` average refresh
- `app/controllers/games_controller.rb` — Catalog browsing, filtering, random game picker, and game CRUD
- `app/controllers/ratings_controller.rb` — Creating and deleting subjective game reviews
- `app/views/games/` — Index grid, game detail & rating form, and add/edit game templates
- `app/assets/stylesheets/application.css` — Responsive tabletop-themed styling
- `db/seeds.rb` — Idempotent seed data for 10 board games and initial community reviews
- `test/` — Model and integration tests
