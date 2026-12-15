# frozen_string_literal: true

RSpec.describe 'spotlight/sir_trevor/blocks/_iframe_block.html.erb', type: :view do
  let(:partial) { 'spotlight/sir_trevor/blocks/iframe_block' }
  let(:block) do
    SirTrevorRails::Block.new({ type: 'iframe', data: {} }, nil)
  end

  it 'renders iframes' do
    block.code = "<iframe src='xyz'></iframe>"
    render partial:, locals: { iframe_block: block }
    expect(rendered).to have_css 'iframe[src="xyz"]'
  end

  it 'preserves the style and allow attributes' do
    block.code = '<iframe src="xyz" style="height: 31.25rem; width: 100%;" allow="clipboard-write"></iframe>'
    render partial:, locals: { iframe_block: block }
    expect(rendered).to have_css 'iframe[src="xyz"][style="height:31.25rem;width:100%;"][allow="clipboard-write"]'
  end

  it 'scrubs unsafe CSS from the style attribute' do
    block.code = '<iframe src="xyz" style="height: 10px; background: url(javascript:alert(1))"></iframe>'
    render partial:, locals: { iframe_block: block }
    expect(rendered).to have_css 'iframe[style="height:10px;"]'
  end

  it 'strips extra markup from the code' do
    block.code = '<a><b></b></a>'
    render partial:, locals: { iframe_block: block }
    expect(rendered).to be_blank
  end
end
