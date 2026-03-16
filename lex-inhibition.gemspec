# frozen_string_literal: true

require_relative 'lib/legion/extensions/inhibition/version'

Gem::Specification.new do |spec|
  spec.name          = 'lex-inhibition'
  spec.version       = Legion::Extensions::Inhibition::VERSION
  spec.authors       = ['Matthew Iverson']
  spec.email         = ['matt@legionIO.com']
  spec.summary       = 'Executive inhibition and impulse control for LegionIO cognitive agents'
  spec.description   = 'Models prefrontal cortex inhibitory control: suppresses impulsive responses, delays gratification, and maintains self-regulation'
  spec.homepage      = 'https://github.com/LegionIO/lex-inhibition'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.4'

  spec.files = Dir['lib/**/*']
  spec.require_paths = ['lib']

  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.add_development_dependency 'legion-gaia'
end
