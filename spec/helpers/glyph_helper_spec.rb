RSpec.describe GlyphHelper do
  describe 'glyph helper' do
    it 'renders an span with glyphicon classes' do
      expect(helper.glyph('foo')).to match(/<span class=\"glyphicon glyphicon-foo\" aria-hidden=\"true\"><\/span>/)
    end

    it 'special mappings' do
      sample = GlyphHelper::GLYPHS.to_a.sample[0]
      expect(helper.glyph(sample)).to match(GlyphHelper::GLYPHS[sample])
    end

    it 'hides the icon from screen readers, also when it has a title' do
      expect(helper.glyph('pencil', 'Edit')).to include('aria-hidden="true"')
    end
  end
end
