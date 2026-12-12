# Never publish PDFs that sit at the repository root; only papers/ holds public PDFs.
# (Jekyll's `exclude` globs also match inside subfolders, so a "*.pdf" entry there would drop papers/ too.)
Jekyll::Hooks.register :site, :after_init do |site|
  root_pdfs = Dir.glob(File.join(site.source, "*.pdf")).map { |f| File.basename(f) }
  site.exclude.concat(root_pdfs - site.exclude)
end
