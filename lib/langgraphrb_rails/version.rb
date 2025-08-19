module LanggraphrbRails
  # Current version of the gem
  VERSION = "0.1.0"
  
  # Minimum required version of langgraph_rb
  LANGGRAPH_RB_MIN_VERSION = "0.1.2"
  
  # Minimum required version of Rails
  RAILS_MIN_VERSION = "6.0.0"
  
  # Maximum supported version of Rails
  RAILS_MAX_VERSION = "8.0.2"
  
  # Version history
  VERSION_HISTORY = {
    "0.1.0" => "Initial release with generators, helpers, stores, and middleware. Improved compatibility with Rails 7.1.x and 8.x."
  }
  
  # Returns the version information as a hash
  def self.version_info
    {
      version: VERSION,
      langgraph_rb_min_version: LANGGRAPH_RB_MIN_VERSION,
      rails_min_version: RAILS_MIN_VERSION,
      rails_max_version: RAILS_MAX_VERSION
    }
  end
end
