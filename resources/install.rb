property :name, String, default: ''

property :repository, String, default: 'https://github.com/rbenv/ruby-build.git'
property :checkout_path, String, default: lazy { ::File.join(Chef::Config[:file_cache_path], 'ruby-build') }, regex: %r{\A/}
property :install_prefix, String, default: '/usr/local', regex: %r{\A/}
property :manage_packages, [true, false], default: true
property :install_timeout, Integer, callbacks: { 'must be positive' => ->(value) { value > 0 } }

property :git_ref, String,
  default: 'master',
  description: 'Git reference to download, set to a tag to get a specific version'

unified_mode true if respond_to? :unified_mode

action :install do
  src_path = new_resource.checkout_path
  installed = ::File.join(new_resource.install_prefix, 'bin', 'ruby-build')
  source_binary = ::File.join(src_path, 'bin', 'ruby-build')

  if new_resource.manage_packages
    if platform_family?('rhel')
      if node['platform_version'].to_i == 9
        package 'yum-utils'

        execute 'yum-config-manager --enable crb' do
          not_if 'yum-config-manager --dump crb | grep -q "enabled = 1"'
        end
      elsif node['platform_version'].to_i == 8
        package 'yum-utils'

        execute 'yum-config-manager --enable powertools' do
          not_if 'yum-config-manager --dump powertools | grep -q "enabled = 1"'
        end
      end

      yum_epel 'default'
    end

    package %w(tar bash curl git) unless platform_family?('mac_os_x', 'freebsd')
  end

  git src_path do
    repository new_resource.repository
    revision new_resource.git_ref unless new_resource.git_ref == 'master'
    retries 5
    retry_delay 5
  end

  execute 'Install ruby-build' do
    cwd src_path
    command %(sh ./install.sh)
    environment('PREFIX' => new_resource.install_prefix)
    timeout new_resource.install_timeout if new_resource.install_timeout
    not_if do
      ::File.executable?(installed) &&
        shell_out!(source_binary, '--version').stdout == shell_out!(installed, '--version').stdout
    end
  end
end
