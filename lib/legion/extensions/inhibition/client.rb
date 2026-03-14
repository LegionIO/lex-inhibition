# frozen_string_literal: true

require 'legion/extensions/inhibition/helpers/constants'
require 'legion/extensions/inhibition/helpers/impulse'
require 'legion/extensions/inhibition/helpers/inhibition_model'
require 'legion/extensions/inhibition/helpers/inhibition_store'
require 'legion/extensions/inhibition/runners/inhibition'

module Legion
  module Extensions
    module Inhibition
      class Client
        include Runners::Inhibition

        attr_reader :inhibition_store

        def initialize(inhibition_store: nil, **)
          @inhibition_store = inhibition_store || Helpers::InhibitionStore.new
        end
      end
    end
  end
end
