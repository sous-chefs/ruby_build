# ruby_build_install

Install Ruby Build and all package dependencies

Installs ruby-build binary to `/usr/local/bin/ruby-build`

## Properties

| Property  | Ruby Type | Default  | Description                                                       |
| --------- | --------- | -------- | ----------------------------------------------------------------- |
| `git_ref` | `String`  | `master` | Git reference to download, set to a tag to get a specific version |

## Example Usage

Install Ruby 2.6.0

```ruby
# recipes/default.rb
ruby_build_install ''

ruby_build_definition '2.6.0'
```

## Custom installation

Use `repository` to select a trusted mirror of the upstream ruby-build Git
repository. The default is `https://github.com/rbenv/ruby-build.git`.
`checkout_path` defaults to the ruby-build directory in Chef's file cache.
`install_prefix` defaults to `/usr/local`. Both paths must be absolute.

Set `manage_packages false` to skip prerequisite package installation and
repository setup on pre-provisioned hosts. Set `install_timeout` to a positive
number of seconds to override the Chef execute timeout for install.sh.

```ruby
ruby_build_install 'mirror' do
  repository 'https://example.test/ruby-build.git'
  checkout_path '/var/cache/ruby-build'
  install_prefix '/opt/ruby-tools'
  manage_packages false
  install_timeout 120
end
```
