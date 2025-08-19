require 'spec_helper'
require_relative '../lib/langgraphrb_rails/version'

RSpec.describe LanggraphrbRails do
  describe '.version_info' do
    it 'returns version information' do
      info = described_class.version_info
      
      expect(info[:version]).to eq(LanggraphrbRails::VERSION)
      expect(info[:langgraph_rb_min_version]).to eq(LanggraphrbRails::LANGGRAPH_RB_MIN_VERSION)
      expect(info[:rails_min_version]).to eq(LanggraphrbRails::RAILS_MIN_VERSION)
      expect(info[:rails_max_version]).to eq(LanggraphrbRails::RAILS_MAX_VERSION)
    end
  end
end
