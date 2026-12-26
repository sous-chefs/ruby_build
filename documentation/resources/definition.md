# ruby_build_definition

Install a Ruby Definition (Ruby version)

## Properties

| Property      | Ruby Type | Default           | Description                                           |
| ------------- | --------- | ----------------- | ----------------------------------------------------- |
| `definition`  | String    |                   | Version of Ruby to install                            |
| `environment` | Hash      |                   | Environment to pass to the ruby-build install process |
| `group`       | String    |                   | Group to install as                                   |
| `prefix_path` | String    | `/usr/local/ruby` | Location to install Ruby                              |
| `user`        | String    |                   | User to install as                                    |
| `verbose`     | Boolean   | `false`           | Print compilation status to stdout                    |

## Example Usage

### Install Enterprise Ruby

```ruby
ruby_build_install ''

ruby_build_definition "ree-1.8.7-2012.02" do
  environment({ 'CONFIGURE_OPTS' => '--no-tcmalloc' })
end
```

### Install A Ruby For A User

```ruby
ruby_build_definition "maglev-1.0.0" do
  prefix_path "/home/deploy/.rubies/maglev-1.0.0"
  user        "deploy"
  group       "deploy"
end
```

## Custom compiler settings

Set `builder_path` to the absolute path of ruby-build when using a custom
installation prefix. The default is `/usr/local/bin/ruby-build`. Paths may
contain spaces. Set `version_prefix true` to append the Ruby definition to
the destination directory.

Set `manage_dependencies false` to skip compiler package installation.
`build_timeout` overrides the Chef bash timeout in seconds and must be
positive. By default `patch` selects a file from the calling cookbook.
Use `patch_cookbook` to select a dependency that provides the patch.

```ruby
ruby_build_definition '3.3.10' do
  builder_path '/opt/ruby-tools/bin/ruby-build'
  prefix_path '/opt/ruby versions'
  version_prefix true
  patch 'fix issue.patch'
  patch_cookbook 'patches'
  manage_dependencies false
  build_timeout 7200
end
```
