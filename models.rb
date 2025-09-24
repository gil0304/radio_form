require 'bundler/setup'
Bundler.require

ActiveRecord::Base.establish_connection

class Conversation < ActiveRecord::Base
end
