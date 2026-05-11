require 'rails_helper'

RSpec.describe ApplicationMailer, type: :mailer do
  describe '#apply_dynamic_delivery_settings' do
    it 'does not override OAuth SMTP delivery configured by an inbox mailer' do
      mailer = described_class.new
      message = Mail.new
      message.delivery_method(:smtp, authentication: 'xoauth2', address: 'smtp.gmail.com')

      allow(mailer).to receive(:message).and_return(message)
      mailer.instance_variable_set(:@dynamic_delivery_method, :smtp)
      mailer.instance_variable_set(:@dynamic_delivery_options, { address: 'CHANGE-ME-smtp.your-provider.com' })

      mailer.send(:apply_dynamic_delivery_settings)

      expect(message.delivery_method.settings[:address]).to eq('smtp.gmail.com')
      expect(message.delivery_method.settings[:authentication]).to eq('xoauth2')
    end
  end
end
