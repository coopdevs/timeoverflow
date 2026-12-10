RSpec.describe ApplicationHelper do
  describe 'avatar_url' do
    it 'returns the avatar when it is attached' do
      user = Fabricate(:user)
      filename = "image.png"
      temp_file = Tempfile.new(filename)
      user.avatar.attach(io: File.open(temp_file.path), filename: 'name.png', content_type: 'image/png')
      temp_file.close
      temp_file.unlink
      img = helper.avatar_url(user, 50)

      expect(img.class).to eq(ActiveStorage::VariantWithRecord)
      expect(img.variation.transformations[:resize_to_fit]).to eq([50, 50])
      expect(img.blob.filename).to eq("name.png")
    end

    it 'returns url to gravatar when there is no avatar attached' do
      user = Fabricate(:user)
      gravatar_id = Digest::MD5.hexdigest(user.email).downcase

      expect(helper.avatar_url(user, 50)).to eq("https://www.gravatar.com/avatar/#{gravatar_id}.png?d=identicon&gravatar=hashed&set=set1&size=50x50")
    end

    context 'with DEFAULT_AVATAR=initials' do
      before do
        allow(ENV).to receive(:fetch).and_call_original
        allow(ENV).to receive(:fetch).with("DEFAULT_AVATAR", "gravatar").and_return("initials")
      end

      def svg_for(user, size = 50)
        url = helper.avatar_url(user, size)
        expect(url).to start_with("data:image/svg+xml;charset=utf-8,")
        CGI.unescape(url.delete_prefix("data:image/svg+xml;charset=utf-8,"))
      end

      it 'returns a local picture with the initials instead of a gravatar url' do
        user = Fabricate(:user, username: "anna nowak")
        svg = svg_for(user)

        expect(svg).to include(">AN</text>")
        expect(svg).to include('width="50" height="50"')
        expect(svg).not_to include("gravatar")
      end

      it 'uses the first letter of a single name and keeps accented letters' do
        expect(svg_for(Fabricate(:user, username: "łucja"))).to include(">Ł</text>")
      end

      it 'uses a question mark when the name has no letters or digits' do
        expect(svg_for(Fabricate(:user, username: "--"))).to include(">?</text>")
      end

      it 'gives the same user the same colour every time' do
        user = Fabricate(:user, username: "anna nowak")

        expect(helper.avatar_url(user, 50)).to eq(helper.avatar_url(user, 50))
      end

      it 'still returns the uploaded picture when there is one' do
        user = Fabricate(:user)
        user.avatar.attach(io: StringIO.new("png"), filename: "name.png", content_type: "image/png")

        expect(helper.avatar_url(user, 50).class).to eq(ActiveStorage::VariantWithRecord)
      end
    end
  end

  describe 'seconds_to_hm' do
    it 'with 0 returns the default value' do
      expect(helper.seconds_to_hm(0)).to eq("&mdash;")
      expect(helper.seconds_to_hm(0, 0)).to eq(0)
    end

    it 'with non-zero returns specific format' do
      expect(helper.seconds_to_hm(10)).to eq("0:00")
      expect(helper.seconds_to_hm(60)).to eq("0:01")
      expect(helper.seconds_to_hm(-60)).to eq("-0:01")
      expect(helper.seconds_to_hm(3600)).to eq("1:00")
    end
  end

  it 'alert_class returns specific error classes' do
    expect(helper.alert_class('error')).to eq('alert-danger')
    expect(helper.alert_class('alert')).to eq('alert-danger')
    expect(helper.alert_class('notice')).to eq('alert-success')
    expect(helper.alert_class('foo')).to eq('alert-info')
  end
end
