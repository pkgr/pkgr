# -*- encoding: utf-8 -*-
lib = File.expand_path('../lib/', __FILE__)
$:.unshift lib unless $:.include?(lib)

require 'pkgr/version'

Gem::Specification.new do |s|
  s.name                      = "pkgr"
  s.version                   = Pkgr::VERSION
  s.platform                  = Gem::Platform::RUBY
  s.required_ruby_version     = '>= 3.1'
  s.required_rubygems_version = ">= 1.3"
  s.authors                   = ["Cyril Rohr"]
  s.email                     = ["cyril.rohr@gmail.com"]
  s.executables               = ["pkgr"]
  s.homepage                  = "http://github.com/crohr/pkgr"
  s.summary                   = "Package any Ruby, NodeJS or Go app as a deb or rpm package"
  s.description               = "Simplify the deployment of your applications by automatically packaging your application and its dependencies on multiple platforms."

  s.license = 'MIT'

  s.add_dependency('thor', '~> 1.2')
  s.add_dependency('fpm', '~> 1.18')
  # facter 4 holds thor below 1.3.
  s.add_dependency('facter', '~> 4.10')
  s.add_dependency('mixlib-log', '~> 3.2')
  s.add_dependency('mixlib-shellout', '~> 3.4')
  # No longer default gems from Ruby 3.4 and 4.0 on.
  s.add_dependency('base64', '~> 0.2')
  s.add_dependency('logger', '~> 1.6')
  s.add_dependency('ostruct', '~> 0.6')

  s.add_development_dependency('rake', '~> 13')
  s.add_development_dependency('rspec', '~> 3.13')

  s.files = Dir.glob("{lib,data}/**/*") + %w(LICENSE README.md)

  s.rdoc_options = ["--charset=UTF-8"]
  s.extra_rdoc_files = [
    "LICENSE",
    "README.md"
  ]

  s.require_path = 'lib'
end
