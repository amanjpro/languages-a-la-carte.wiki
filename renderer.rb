#!/usr/bin/env ruby

# To use this script, you need both redcarpet and
# github-markup

# sudo gem install redcarpet
# sudo gem install github-markup


# Only md files are supported
ARGV.each do|file|
  require 'github/markup'
  content = GitHub::Markup.render(file, File.read(file))
  fname = "resources/html/" + file[0..-3] + "html"
  output = File.open(fname, "w")
  begin
    output.write(content)
  rescue IOError => e
  ensure
    output.close unless output.nil?
  end
end
