require 'rails_helper'

RSpec.describe Gmail::ApiService do
  describe '#get_message_raw' do
    it 'returns raw RFC822 data unchanged when the Google client already decoded it' do
      channel = instance_double(Channel::Email, provider_config: {}, email: 'agent@gmail.com')
      service = described_class.allocate
      gmail_client = instance_double(Google::Apis::GmailV1::GmailService)
      raw_email = "MIME-Version: 1.0\r\nFrom: Sender <sender@example.com>\r\n\r\nHello"

      service.instance_variable_set(:@service, gmail_client)
      allow(gmail_client).to receive(:get_user_message)
        .with('me', 'gmail-message-id', format: 'raw')
        .and_return(Google::Apis::GmailV1::Message.new(raw: raw_email))

      expect(service.get_message_raw(message_id: 'gmail-message-id')).to eq(raw_email.force_encoding('ASCII-8BIT'))
    end
  end
end
