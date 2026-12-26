# frozen_string_literal: true

require 'spec_helper'

describe 'ruby_build_install' do
  step_into :ruby_build_install
  platform 'ubuntu', '24.04'

  context 'with a mirror and custom locations' do
    recipe do
      ruby_build_install 'mirror' do
        repository 'https://example.test/ruby-build.git'
        git_ref 'v20250101'
        checkout_path '/var/cache/source tree'
        install_prefix '/opt/ruby tools'
        manage_packages false
        install_timeout 90
      end
    end

    it { is_expected.to sync_git('/var/cache/source tree').with(repository: 'https://example.test/ruby-build.git', revision: 'v20250101') }
    it { is_expected.not_to install_package(%w(tar bash curl git)) }
    it do
      is_expected.to run_execute('Install ruby-build').with(
        cwd: '/var/cache/source tree',
        environment: { 'PREFIX' => '/opt/ruby tools' },
        timeout: 90
      )
    end
  end

  context 'with default locations' do
    recipe do
      ruby_build_install 'default'
    end

    it { is_expected.to install_package(%w(tar bash curl git)) }
    it { is_expected.to run_execute('Install ruby-build').with(environment: { 'PREFIX' => '/usr/local' }) }
  end
end
