# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2025-08-16

### Added
- Initial release of langgraphrb_rails
- Rails engine for integrating langgraph_rb with Rails applications
- Generators for creating essential configuration files:
  - `install` generator for setting up initializers and configuration
  - `graph` generator for creating new LangGraphRB graphs
  - `controller` generator for creating controllers that work with LangGraphRB
  - `model` generator for creating models for state persistence
  - `job` generator for creating background jobs
  - `task` generator for creating rake tasks
- Store adapters for different persistence options:
  - Redis store adapter
  - ActiveRecord store adapter
- View helpers for rendering chat interfaces
- CSS styles for chat interfaces
- JavaScript enhancements for chat functionality

### Fixed
- Improved compatibility with Rails 7.1.x by addressing ActionView::Template::Handlers::ERB::ENCODING_FLAG issues
- Added compatibility layer for Rails 8.x in the railtie configuration
- Created compatibility modules for generators to work with Rails 8.x's restructured generator system
- Updated all generator files with compatibility modules to ensure they work with Rails 8.x
- Updated view helpers to use modern Rails patterns and avoid deprecated methods
- Enhanced JavaScript for better error handling in streaming interfaces
- Improved YAML configuration loading with better error handling
