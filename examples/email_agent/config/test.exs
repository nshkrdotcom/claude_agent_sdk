import Config

# Test configuration
config :logger, level: :warning

config :email_agent,
  storage_only: true,
  database_path: "priv/test_emails.db"
