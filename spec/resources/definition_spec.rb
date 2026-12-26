# frozen_string_literal: true

require 'spec_helper'
require 'shellwords'

describe 'ruby_build_definition' do
  step_into :ruby_build_definition
  platform 'ubuntu', '24.04'

  context 'with custom paths and patch' do
    recipe do
      ruby_build_definition '3.3.10' do
        builder_path '/opt/ruby tools/bin/ruby-build'
        prefix_path '/opt/ruby versions'
        version_prefix true
        patch 'fix issue.patch'
        patch_cookbook 'patches'
        verbose true
        manage_dependencies false
        build_timeout 7200
      end
    end

    it 'preserves argument boundaries and reads the patch from the cache' do
      command = chef_run.bash('ruby-build 3.3.10').code
      expect(Shellwords.split(command)).to eq([
                                                '/opt/ruby tools/bin/ruby-build', '--verbose', '--patch',
                                                '3.3.10', '/opt/ruby versions/3.3.10', '<', ::File.join(Chef::Config[:file_cache_path], 'fix issue.patch')
                                              ])
    end

    it { is_expected.to run_bash('ruby-build 3.3.10').with(timeout: 7200) }
    it { is_expected.to create_cookbook_file(::File.join(Chef::Config[:file_cache_path], 'fix issue.patch')).with(cookbook: 'patches') }
    it { expect(chef_run.resource_collection.grep(Chef::Resource::Package)).to be_empty }
  end

  context 'with default compiler settings' do
    recipe do
      ruby_build_definition '3.3.10'
    end

    it { is_expected.to run_bash('ruby-build 3.3.10').with(code: '/usr/local/bin/ruby-build 3.3.10 /usr/local/ruby') }
    it { expect(chef_run.resource_collection.grep(Chef::Resource::Package)).not_to be_empty }
  end
end
