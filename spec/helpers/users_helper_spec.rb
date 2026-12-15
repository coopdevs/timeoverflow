RSpec.describe UsersHelper do
  describe '#user_field_visible?' do
    before { allow(ENV).to receive(:fetch).and_call_original }

    it 'shows every field by default' do
      allow(ENV).to receive(:fetch).with("HIDDEN_USER_FIELDS", "").and_return("")

      expect(helper.user_field_visible?(:gender)).to be(true)
      expect(helper.user_field_visible?(:postcode)).to be(true)
    end

    it 'hides the optional fields listed in HIDDEN_USER_FIELDS' do
      allow(ENV).to receive(:fetch).with("HIDDEN_USER_FIELDS", "").and_return("gender, postcode")

      expect(helper.user_field_visible?(:gender)).to be(false)
      expect(helper.user_field_visible?("postcode")).to be(false)
      expect(helper.user_field_visible?(:alt_phone)).to be(true)
    end

    it 'never hides required or unknown fields' do
      allow(ENV).to receive(:fetch).with("HIDDEN_USER_FIELDS", "").and_return("email,username,phone")

      expect(helper.user_field_visible?(:email)).to be(true)
      expect(helper.user_field_visible?(:username)).to be(true)
      expect(helper.user_field_visible?(:phone)).to be(true)
    end
  end

  describe '#phone_to' do
    it 'links to a tel: URI without slashes' do
      expect(helper.phone_to('600112233')).to eq('<a href="tel:600112233">600112233</a>')
    end

    it 'removes whitespace from the URI but keeps it in the link text' do
      expect(helper.phone_to('+34 600 11 22 33'))
        .to eq('<a href="tel:+34600112233">+34 600 11 22 33</a>')
    end

    it 'renders nothing when there is no phone' do
      expect(helper.phone_to(nil)).to be_nil
      expect(helper.phone_to('')).to be_nil
      expect(helper.phone_to('  ')).to be_nil
    end
  end
end
