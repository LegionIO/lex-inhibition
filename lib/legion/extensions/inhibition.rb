# frozen_string_literal: true

require 'legion/extensions/inhibition/version'
require 'legion/extensions/inhibition/helpers/constants'
require 'legion/extensions/inhibition/helpers/impulse'
require 'legion/extensions/inhibition/helpers/inhibition_model'
require 'legion/extensions/inhibition/helpers/inhibition_store'
require 'legion/extensions/inhibition/runners/inhibition'
require 'legion/extensions/inhibition/client'

module Legion
  module Extensions
    module Inhibition
      extend Legion::Extensions::Core if Legion::Extensions.const_defined?(:Core)
    end
  end
end
