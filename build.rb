# Builds the three HTML pages from the content in /content.
#
#   ruby build.rb
#
# Netlify runs this automatically after every change made in the admin panel.
# You never need to edit the generated .html files by hand.

require "json"
require "cgi"

DIR = File.expand_path(__dir__)

def load(name)
  JSON.parse(File.read(File.join(DIR, "content", name), encoding: "UTF-8"))
end

def h(s)
  CGI.escapeHTML(s.to_s)
end

# "/images/x.webp" -> "images/x.webp" (relative, so the pages also open from disk)
def src(path)
  path.to_s.sub(%r{\A/}, "")
end

# ---------- image size (webp, png, jpeg, gif), without extra libraries ----------
def image_size(path)
  file = File.join(DIR, src(path))
  return nil unless File.file?(file)
  b = File.binread(file, 256 * 1024).bytes
  if b[0, 4] == "RIFF".bytes && b[8, 4] == "WEBP".bytes
    case b[12, 4].pack("C*")
    when "VP8 " then [(b[26] | b[27] << 8) & 0x3FFF, (b[28] | b[29] << 8) & 0x3FFF]
    when "VP8L" then [1 + (b[21] | (b[22] & 0x3F) << 8), 1 + (b[22] >> 6 | b[23] << 2 | (b[24] & 0x0F) << 10)]
    when "VP8X" then [1 + (b[24] | b[25] << 8 | b[26] << 16), 1 + (b[27] | b[28] << 8 | b[29] << 16)]
    end
  elsif b[0, 8] == [137, 80, 78, 71, 13, 10, 26, 10]
    [b[16, 4].pack("C*").unpack1("N"), b[20, 4].pack("C*").unpack1("N")]
  elsif b[0, 3] == "GIF".bytes
    [b[6] | b[7] << 8, b[8] | b[9] << 8]
  elsif b[0] == 0xFF && b[1] == 0xD8
    i = 2
    while i + 9 < b.size
      i += 1 while b[i] == 0xFF && b[i + 1] == 0xFF
      marker = b[i + 1]
      len = b[i + 2] << 8 | b[i + 3]
      if (0xC0..0xCF).cover?(marker) && ![0xC4, 0xC8, 0xCC].include?(marker)
        return [b[i + 7] << 8 | b[i + 8], b[i + 5] << 8 | b[i + 6]]
      end
      i += 2 + len
    end
    nil
  end
rescue StandardError
  nil
end

# <img> with width/height (prevents jumping while loading) and lazy loading
def img(path, alt, eager: false, extra: "")
  w, hgt = image_size(path)
  dims = w ? %( width="#{w}" height="#{hgt}") : ""
  loading = eager ? "" : %( loading="lazy")
  %(<img src="#{h(src(path))}" alt="#{h(alt)}"#{dims}#{loading} decoding="async"#{extra}>)
end

# Aspect ratio, so two images side by side get exactly the same height
def ratio(path)
  w, hgt = image_size(path)
  w && hgt && hgt > 0 ? (w.to_f / hgt).round(4) : 1
end

def pair(left, right, alt_left, alt_right, eager: false)
  <<~HTML
    <div class="pair">
      <div class="pair__item" style="flex: #{ratio(left)} 1 0">#{img(left, alt_left, eager: eager)}</div>
      <div class="pair__item" style="flex: #{ratio(right)} 1 0">#{img(right, alt_right, eager: eager)}</div>
    </div>
  HTML
end

def with_cm(dims)
  d = dims.to_s.strip
  return "" if d.empty?
  d =~ /cm\z/i ? d : "#{d} cm"
end

HOME = load("home.json")
INSTAGRAM_URL = "https://www.instagram.com/#{HOME['instagram'].to_s.delete('@')}/"
INSTAGRAM_ICON = '<svg class="ig-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4.2"/><circle cx="17.3" cy="6.7" r="1" class="dot"/></svg>'

PAGES = [
  ["index.html", "home"],
  ["output-on-canvas.html", "output on canvas"],
  ["design-output.html", "design output"],
]

def layout(file, title, description, body)
  nav = PAGES.map do |href, label|
    current = href == file ? ' aria-current="page"' : ""
    %(<a href="#{href}"#{current}>#{label}</a>)
  end.join("\n        ")
  page_title = file == "index.html" ? "Maxim Lahousse — output" : "#{title} — Maxim Lahousse"
  # Title block (name + tagline + subtitle) on every page. On the home page the name is
  # the page's main heading; on the other pages it links back to home.
  name = if file == "index.html"
           %(<h1 class="hero__name">#{h(HOME['name'])}</h1>)
         else
           %(<p class="hero__name"><a href="index.html">#{h(HOME['name'])}</a></p>)
         end
  subtitle = HOME["subtitle"].to_s.strip.empty? ? "" : %(\n  <p class="hero__subtitle">#{h(HOME['subtitle'])}</p>)
  hero = %(<section class="hero">\n  #{name}\n  <p class="hero__tagline">#{h(HOME['tagline'])}</p>#{subtitle}\n</section>)
  <<~HTML
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#f8f3ea">
  <meta name="color-scheme" content="light">
      <title>#{h(page_title)}</title>
      <meta name="description" content="#{h(description)}">
      <meta property="og:title" content="#{h(page_title)}">
      <meta property="og:description" content="#{h(description)}">
      <meta property="og:image" content="#{h(src(HOME['photo']))}">
      <link rel="icon" href="favicon.svg" type="image/svg+xml">
      <link rel="stylesheet" href="css/style.css">
    </head>
    <body>
      <header class="site-header">
        <nav class="site-nav" aria-label="Main">
          #{nav}
        </nav>
      </header>
      <main>
    #{hero}
    #{body}
      </main>
      <footer class="site-footer">
        <span>&copy; #{Time.now.year} Maxim Lahousse</span>
        <a href="#{INSTAGRAM_URL}" target="_blank" rel="noopener">instagram</a>
      </footer>
    </body>
    </html>
  HTML
end

# ---------- home ----------
def build_home
  bio = HOME["bio"].to_s.split(/\n\s*\n/).map { |p| "<p>#{h(p.strip)}</p>" }.join("\n")
  cv = (HOME["exhibitions"] || []).map do |e|
    city = e["city"].to_s.strip.empty? ? "" : %(, <span class="cv__city">#{h(e['city'])}</span>)
    %(<li><span class="cv__year">#{h(e['year'])}</span><span class="cv__text">#{h(e['title'])}#{city}</span></li>)
  end.join("\n")

  body = <<~HTML
    <section class="about">
      <div class="about__photo">
        #{img(HOME['photo'], 'Maxim Lahousse', eager: true)}
        <a class="button" href="#{INSTAGRAM_URL}" target="_blank" rel="noopener">#{INSTAGRAM_ICON}<span>Follow on Instagram</span></a>
      </div>
      <div class="about__text">
        <h2 class="label">biography</h2>
        <div class="bio">
    #{bio}
        </div>
      </div>
      <div class="about__cv">
        <h2 class="label">exhibitions</h2>
        <ul class="cv">
    #{cv}
        </ul>
      </div>
    </section>
  HTML
  layout("index.html", "home", "Maxim Lahousse (1996) is a Belgian painter and designer. Biography, exhibitions and portfolio.", body)
end

# ---------- output on canvas ----------
# Display height (in % of the screen height) based on the real size of the work.
# The biggest canvases (200 cm) get 84% of the screen; smaller works scale down
# with a softened curve (power 0.4), so they stay in proportion without becoming tiny.
MAX_VH = 84.0
BIGGEST_CM = 200.0
CURVE = 0.4

def display_height(dimensions, aspect)
  nums = dimensions.to_s.scan(/\d+(?:[.,]\d+)?/).map { |n| n.tr(",", ".").to_f }.first(2)
  return 45.0 if nums.size < 2 || nums.min <= 0
  # Orientation comes from the photo: the longer side of the photo is the longer real side.
  height_cm = aspect >= 1 ? nums.min : nums.max
  vh = MAX_VH * ([height_cm, BIGGEST_CM].min / BIGGEST_CM)**CURVE
  vh.clamp(30.0, MAX_VH).round(1)
end

def build_canvas
  works = load("canvas.json")["works"] || []
  items = works.each_with_index.map do |w, i|
    eager = i < 2
    # status: "sold", "available", "more info soon" or empty (no label).
    # Older entries may still have sold: true from before the status field existed.
    status = w["status"].to_s.strip
    status = "sold" if status.empty? && w["sold"] == true
    title = status.empty? ? w["title"] : "#{w['title']} – #{status}"
    caption = [title, with_cm(w["dimensions"])].reject { |s| s.to_s.strip.empty? }
    figcaption = caption.map { |c| "<span>#{h(c)}</span>" }.join
    a1 = ratio(w["image"])
    if w["image_right"].to_s.strip.empty?
      media = img(w["image"], w["title"], eager: eager)
      cls = "work"
      aspect = a1
    else
      media = pair(w["image"], w["image_right"], "#{w['title']} (left)", "#{w['title']} (right)", eager: eager)
      cls = "work work--diptych"
      aspect = a1 + ratio(w["image_right"])
    end
    style = "--h: #{display_height(w['dimensions'], a1)}; --a: #{aspect.round(4)}"
    <<~HTML
      <figure class="#{cls}" style="#{style}">
        <div class="work__media">#{media}</div>
        <figcaption>#{figcaption}</figcaption>
      </figure>
    HTML
  end.join("\n")

  body = <<~HTML
    <h1 class="visually-hidden">output on canvas</h1>
    <section class="canvas-list">
    #{items}
    </section>
  HTML
  layout("output-on-canvas.html", "output on canvas", "Paintings by Maxim Lahousse.", body)
end

# ---------- design output ----------
def build_design
  works = load("design.json")["works"] || []
  items = works.each_with_index.map do |w, i|
    eager = i < 1
    line2 = [w["materials"], with_cm(w["dimensions"])].reject { |s| s.to_s.strip.empty? }.join(", ")
    figcaption = "<span>#{h(w['title'])}</span>" + (line2.empty? ? "" : "<span>#{h(line2)}</span>")
    media = if w["detail"].to_s.strip.empty?
              %(<div class="single">#{img(w['image'], w['title'], eager: eager)}</div>)
            else
              pair(w["image"], w["detail"], w["title"], "#{w['title']} (detail)", eager: eager)
            end
    <<~HTML
      <figure class="design-work">
        #{media}
        <figcaption>#{figcaption}</figcaption>
      </figure>
    HTML
  end.join("\n")

  body = <<~HTML
    <h1 class="visually-hidden">design output</h1>
    <section class="design-list">
    #{items}
    </section>
  HTML
  layout("design-output.html", "design output", "Objects, lamps and furniture designed and made by Maxim Lahousse.", body)
end

{
  "index.html" => build_home,
  "output-on-canvas.html" => build_canvas,
  "design-output.html" => build_design,
}.each do |file, html|
  File.write(File.join(DIR, file), html)
  puts "built #{file}"
end
