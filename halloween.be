# @name Halloween
# @desc Animated jack-o'-lantern, flying bat, ghost, countdown & spooky humor (52x16 & 32x8)
# @version 1.0
# @config countdown_days number "Countdown days before Oct 31" default=22 min=0 max=60
# @config show_eve_timer bool "Live HH:MM:SS timer on Oct 30" default=true
# @config test_mode number "Test mode (0=auto, 1=days, 2=eve, 3=halloween)" default=0 min=0 max=3
# @config always_show bool "Always show (off-season preview)" default=false

class Halloween
  var start_ms
  var show_count
  var jokes
  var current_text
  var text_w
  var is_halloween
  var days_until

  # Interactive Trick-or-Treat state (Select opens prompt, Left=TRICK, Right=TREAT)
  var tot_mode
  var tot_stage
  var tot_is_treat
  var tot_start_ms
  var tot_result
  var tot_labels
  var tot_glyphs
  var tot_bg_colors
  var tot_fg_colors

  # Config values
  var countdown_days
  var show_eve_timer
  var test_mode
  var always_show

  def init()
    self.start_ms = 0
    self.show_count = 0
    self.is_halloween = false
    self.days_until = -1
    self.current_text = ""
    self.text_w = 0
    self.tot_mode = false
    self.tot_stage = 0
    self.tot_is_treat = false
    self.tot_start_ms = 0
    self.tot_result = 0

    self.countdown_days = store.get("countdown_days")
    if self.countdown_days == nil self.countdown_days = 22 end

    self.show_eve_timer = store.get("show_eve_timer")
    if self.show_eve_timer == nil self.show_eve_timer = true end

    self.test_mode = store.get("test_mode")
    if self.test_mode == nil self.test_mode = 0 end

    self.always_show = store.get("always_show")
    if self.always_show == nil self.always_show = false end

    self.jokes = [
      "HAPPY HALLOWEEN! TRICK OR TREAT!",
      "BOO! DID I SCARE YOUR PIXELS?",
      "CANDY TAX: 20% FOR PARENTS!",
      "GHOSTS JUST WANNA HAVE FUN!",
      "CREEPIN' IT REAL ALL NIGHT!",
      "WITCH WAY TO THE CANDY BOWL?",
      "ENTER IF YOU DARE... FOR SNACKS!",
      "TOO CUTE TO SPOOK! HAPPY HALLOWEEN!"
    ]

    self.tot_labels = [
      "TREAT! FULL-SIZE CANDY BAR!",
      "TRICK! SPOOKY GHOST BOO!",
      "TREAT! EXTRA REESE'S CUP!",
      "TREAT! WITCH'S BREW BONUS!"
    ]

    # 3x5 glyphs: Candy, Ghost, Pumpkin, Bat
    self.tot_glyphs = [
      ["101", "010", "111", "010", "101"], # Candy
      ["010", "111", "101", "111", "101"], # Ghost
      ["010", "111", "101", "111", "010"], # Pumpkin
      ["101", "111", "111", "010", "000"]  # Bat
    ]

    self.tot_bg_colors = [
      0x3A124A, # deep purple
      0x1A1A3A, # midnight blue
      0x4A1E04, # dark pumpkin
      0x103818  # slime green dark
    ]

    self.tot_fg_colors = [
      0xFF55CC, # candy pink
      0xDDEEFF, # ghost white
      0xFF8800, # pumpkin orange
      0x55FF44  # neon green
    ]

    self.update_calendar()
    self.pick_message()
  end

  def day_of_year(y, m, d)
    var mdays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334]
    var doy = mdays[m - 1] + d
    if m > 2 && ((y % 4 == 0 && y % 100 != 0) || (y % 400 == 0))
      doy += 1
    end
    return doy
  end

  def days_in_year(y)
    if (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0)
      return 366
    end
    return 365
  end

  def update_calendar()
    if self.test_mode == 1
      self.is_halloween = false
      self.days_until = 13
      return
    elif self.test_mode == 2
      self.is_halloween = false
      self.days_until = 1
      return
    elif self.test_mode == 3
      self.is_halloween = true
      self.days_until = 0
      return
    end

    var y = year()
    var m = month()
    var d = day()

    var h_doy = self.day_of_year(y, 10, 31)
    var today_doy = self.day_of_year(y, m, d)

    if today_doy == h_doy
      self.is_halloween = true
      self.days_until = 0
    elif today_doy < h_doy
      self.is_halloween = false
      self.days_until = h_doy - today_doy
    else
      self.is_halloween = false
      if self.always_show
        self.days_until = (self.days_in_year(y) - today_doy) + self.day_of_year(y + 1, 10, 31)
      else
        self.days_until = -1
      end
    end
  end

  def should_show()
    self.update_calendar()
    if self.is_halloween
      return true
    end
    if self.days_until >= 1 && self.days_until <= self.countdown_days
      return true
    end
    return self.always_show
  end

  def pick_message()
    if self.is_halloween
      var line = self.jokes[self.show_count % size(self.jokes)]
      if height() >= 16
        self.current_text = line
      else
        self.current_text = "BOO! " + line
      end
    elif self.days_until == 1
      self.current_text = "HALLOWEEN TOMORROW! GET YOUR COSTUME READY!"
    elif self.days_until > 1
      self.current_text = str(self.days_until) + " DAYS TIL HALLOWEEN! STAY SPOOKY!"
    else
      self.current_text = "HAPPY HALLOWEEN! ALWAYS SPOOKY SEASON!"
    end
    self.text_w = size(self.current_text) * 4
  end

  def on_show()
    self.update_calendar()
    self.start_ms = now_ms()
    self.tot_mode = false
    self.pick_message()
    self.show_count += 1
  end

  def loop()
    var prev_h = self.is_halloween
    var prev_d = self.days_until
    self.update_calendar()
    if self.is_halloween != prev_h || self.days_until != prev_d
      self.pick_message()
      self.start_ms = now_ms()
    end
  end

  def duration()
    if self.tot_mode
      return 60000
    end
    if !self.is_halloween && self.days_until >= 1
      return 20000
    end
    var scroll_px = self.text_w + width()
    var scroll_ms = scroll_px * 52
    var total = 4400 + scroll_ms + 800
    if total < 10000 total = 10000 end
    if total > 24000 total = 24000 end
    return total
  end

  def on_button(btn)
    if btn == "select"
      if self.tot_mode && self.tot_stage == 1
        # Select during prompt picks randomly
        var pick_treat = ((now_ms() / 7) + self.show_count) % 2 == 0
        self.tot_is_treat = pick_treat
        self.tot_result = pick_treat ? ((((now_ms() / 11) % 2) == 0) ? 0 : 2) : ((((now_ms() / 11) % 2) == 0) ? 1 : 3)
        self.tot_stage = 2
        self.tot_start_ms = now_ms()
      else
        self.tot_mode = true
        self.tot_stage = 1
        self.tot_start_ms = now_ms()
      end
      return true
    elif btn == "left" || btn == "right"
      if self.tot_mode
        if self.tot_stage == 1
          self.tot_is_treat = (btn == "right")
          if self.tot_is_treat
            self.tot_result = (((now_ms() / 7) + self.show_count) % 2 == 0) ? 0 : 2
          else
            self.tot_result = (((now_ms() / 7) + self.show_count) % 2 == 0) ? 1 : 3
          end
          self.tot_stage = 2
          self.tot_start_ms = now_ms()
        elif (now_ms() - self.tot_start_ms) > 500
          self.tot_mode = false
          self.tot_stage = 0
          self.start_ms = now_ms()
        end
      elif !self.is_halloween && self.days_until >= 1
        # Toggle between Countdown (0-10s) and Haunted scene (10-20s)
        var el = now_ms() - self.start_ms
        self.start_ms = (el < 10000) ? (now_ms() - 10000) : now_ms()
      else
        var step = (btn == "right") ? 1 : -1
        var n = size(self.jokes)
        self.show_count = (self.show_count + step + n) % n
        self.pick_message()
        self.start_ms = now_ms() - 4400
      end
      return true
    end
    return false
  end

  def px(x, y, col)
    if x >= 0 && x < width() && y >= 0 && y < height()
      pixel(x, y, col)
    end
  end

  def pad2(n)
    if n < 10 return "0" + str(n) end
    return str(n)
  end

  def midnight_remaining_sec()
    var cur = hour() * 3600 + minute() * 60 + second()
    var rem = 86400 - cur
    if rem < 0 return 0 end
    return rem
  end

  def glow_color(t)
    var f = (t / 130) % 4
    if f == 0 return 0xFFEE33 end
    if f == 1 return 0xFFBB11 end
    if f == 2 return 0xFFFF66 end
    return 0xFF9900
  end

  # 10x12 animated Jack-o'-Lantern for 52x16
  def draw_pumpkin_large(t, ox, oy)
    var stem = 0x22AA33
    var body = 0xFF6600
    var dark = 0xCC4400
    var lite = 0xFF8811
    var glow = self.glow_color(t)

    # Stem
    self.px(ox + 4, oy + 0, stem)
    self.px(ox + 5, oy + 0, 0x33CC44)
    self.px(ox + 4, oy + 1, stem)
    self.px(ox + 5, oy + 1, stem)

    # Pumpkin rounded body (rows 2..11)
    rect_fill(ox + 2, oy + 2, 6, 1, lite)
    rect_fill(ox + 1, oy + 3, 8, 7, body)
    rect_fill(ox + 0, oy + 4, 1, 5, dark)
    rect_fill(ox + 9, oy + 4, 1, 5, dark)
    rect_fill(ox + 2, oy + 10, 6, 1, dark)

    # Subtle vertical ribs
    self.px(ox + 3, oy + 3, dark)
    self.px(ox + 6, oy + 3, dark)
    self.px(ox + 3, oy + 9, dark)
    self.px(ox + 6, oy + 9, dark)

    # Glowing triangular eyes
    self.px(ox + 2, oy + 4, glow)
    self.px(ox + 3, oy + 4, glow)
    self.px(ox + 2, oy + 5, glow)
    self.px(ox + 6, oy + 4, glow)
    self.px(ox + 7, oy + 4, glow)
    self.px(ox + 7, oy + 5, glow)

    # Nose
    self.px(ox + 4, oy + 6, glow)
    self.px(ox + 5, oy + 6, glow)

    # Jagged glowing grin
    self.px(ox + 2, oy + 7, glow)
    self.px(ox + 3, oy + 8, glow)
    self.px(ox + 4, oy + 7, glow)
    self.px(ox + 5, oy + 8, glow)
    self.px(ox + 6, oy + 7, glow)
    self.px(ox + 7, oy + 8, glow)
  end

  # 7x7 Jack-o'-Lantern for 32x8
  def draw_pumpkin_small(t, ox, oy)
    var glow = self.glow_color(t)
    self.px(ox + 3, oy + 0, 0x22AA33)
    rect_fill(ox + 1, oy + 1, 5, 5, 0xFF6600)
    self.px(ox + 0, oy + 2, 0xCC4400)
    self.px(ox + 0, oy + 3, 0xCC4400)
    self.px(ox + 0, oy + 4, 0xCC4400)
    self.px(ox + 6, oy + 2, 0xCC4400)
    self.px(ox + 6, oy + 3, 0xCC4400)
    self.px(ox + 6, oy + 4, 0xCC4400)
    rect_fill(ox + 2, oy + 6, 3, 1, 0xCC4400)
    # Eyes & mouth
    self.px(ox + 2, oy + 2, glow)
    self.px(ox + 4, oy + 2, glow)
    self.px(ox + 2, oy + 4, glow)
    self.px(ox + 3, oy + 5, glow)
    self.px(ox + 4, oy + 4, glow)
  end

  # Animated flying bat
  def draw_bat(bx, by, t)
    var wing_up = ((t / 140) % 2 == 0)
    var col = 0xAA44FF
    var eye = 0xFF2244
    self.px(bx, by, col)
    self.px(bx - 1, by, eye)
    self.px(bx + 1, by, eye)
    if wing_up
      self.px(bx - 2, by - 1, col)
      self.px(bx - 3, by - 2, col)
      self.px(bx + 2, by - 1, col)
      self.px(bx + 3, by - 2, col)
    else
      self.px(bx - 2, by + 1, col)
      self.px(bx - 3, by + 1, col)
      self.px(bx + 2, by + 1, col)
      self.px(bx + 3, by + 1, col)
    end
  end

  # Bobbing pixel ghost (5x6)
  def draw_ghost(gx, gy, t)
    var w = 0xDDEEFF
    var s = 0x99BBDD
    var eye = 0x111133
    rect_fill(gx + 1, gy + 0, 3, 1, w)
    rect_fill(gx + 0, gy + 1, 5, 4, w)
    self.px(gx + 1, gy + 2, eye)
    self.px(gx + 3, gy + 2, eye)
    # Wavy bottom
    var wave = (t / 220) % 2
    if wave == 0
      self.px(gx + 0, gy + 5, s)
      self.px(gx + 2, gy + 5, w)
      self.px(gx + 4, gy + 5, s)
    else
      self.px(gx + 1, gy + 5, w)
      self.px(gx + 3, gy + 5, w)
    end
  end

  # Full-screen haunted scene for 52x16
  def draw_scene_large(t)
    # Ground line
    rect_fill(0, 15, 52, 1, 0x221033)

    # Crescent moon top-right
    var moon = 0xFFEE88
    self.px(46, 1, moon)
    self.px(47, 1, moon)
    self.px(45, 2, moon)
    self.px(45, 3, moon)
    self.px(46, 4, moon)
    self.px(47, 4, moon)

    # Twinkling spooky stars
    var stars = [[3, 1], [11, 2], [19, 1], [29, 2], [38, 1], [42, 4], [15, 5]]
    for i: 0..size(stars) - 1
      var phase = ((t / 320) + i * 2) % 4
      var col = (phase == 0) ? 0xBB66FF : ((phase == 2) ? 0xFF9933 : 0x331855)
      self.px(stars[i][0], stars[i][1], col)
    end

    # Center glowing Jack-o'-Lantern
    self.draw_pumpkin_large(t, 21, 4)

    # Left bobbing ghost
    var gy = 7 + (((t / 350) % 2 == 0) ? 0 : 1)
    self.draw_ghost(6, gy, t)

    # Flying bat swooping across upper sky
    var bx = ((t / 90) % 60) - 4
    var by = 3 + (((t / 260) % 2 == 0) ? 0 : 1)
    self.draw_bat(bx, by, t)

    # Right small glowing mini-pumpkin
    self.draw_pumpkin_small(t + 100, 39, 8)
  end

  # Full-screen haunted scene for 32x8
  def draw_scene_small(t)
    self.draw_pumpkin_small(t, 12, 1)
    var bx = ((t / 100) % 38) - 3
    self.draw_bat(bx, 2, t)
    var gy = 1 + (((t / 350) % 2 == 0) ? 0 : 1)
    self.draw_ghost(2, gy, t)
    self.px(28, 1, 0xFFEE88)
    self.px(29, 1, 0xFFEE88)
    self.px(28, 2, 0xFFEE88)
  end

  # Countdown layout for 52x16
  def draw_countdown_large(t)
    self.draw_pumpkin_large(t, 1, 2)
    rect_fill(12, 1, 1, 14, 0x3A1655)

    var top_line = ""
    var bot_line = "HALLOWEEN"
    if self.days_until == 1 && self.show_eve_timer
      var rem = self.midnight_remaining_sec()
      var rh = rem / 3600
      var rm = (rem % 3600) / 60
      var rs = rem % 60
      top_line = self.pad2(rh) + ":" + self.pad2(rm) + ":" + self.pad2(rs)
    elif self.days_until == 1
      top_line = "1 DAY TO"
    else
      top_line = str(self.days_until) + " DAYS TO"
    end

    var top_x = 14 + (38 - text_ink_width(top_line)) / 2
    var bot_x = 14 + (38 - text_ink_width(bot_line)) / 2
    if top_x < 14 top_x = 14 end
    if bot_x < 14 bot_x = 14 end

    text(top_x, 6, top_line, 0xFF8811)
    text(bot_x, 14, bot_line, 0xBB55FF)
  end

  # Countdown layout for 32x8
  def draw_countdown_small(t)
    self.draw_pumpkin_small(t, 0, 1)
    var msg = ""
    if self.days_until == 1 && self.show_eve_timer
      var rem = self.midnight_remaining_sec()
      var rh = rem / 3600
      var rm = (rem % 3600) / 60
      msg = self.pad2(rh) + ":" + self.pad2(rm)
    elif self.days_until == 1
      msg = "1 DAY"
    else
      msg = str(self.days_until) + " DAYS"
    end
    var tx = 8 + (24 - text_ink_width(msg)) / 2
    if tx < 8 tx = 8 end
    text(tx, 6, msg, 0xFF8811)
  end

  # Halloween Day Phase 2: pumpkin on left + scrolling jokes on right
  def draw_phase2_large(scroll_t)
    var header = "HALLOWEEN!"
    var hx = 13 + (39 - text_ink_width(header)) / 2
    if hx < 13 hx = 13 end
    text(hx, 6, header, 0xBB55FF)

    var scroll_x = 52 - (scroll_t / 52)
    var txt_col = (self.show_count % 2 == 0) ? 0xFF8811 : 0x55FF44
    text(scroll_x, 14, self.current_text, txt_col)

    # Mask left panel & draw pumpkin
    rect_fill(0, 0, 13, 16, 0x000000)
    self.draw_pumpkin_large(scroll_t, 1, 2)
    rect_fill(12, 1, 1, 14, 0x3A1655)
  end

  def draw_glyph(idx, ox, oy, col)
    var g = self.tot_glyphs[idx]
    for r: 0..4
      var row = g[r]
      for c: 0..2
        if row[c] == "1"
          self.px(ox + c, oy + r, col)
        end
      end
    end
  end

  def draw_tot_large()
    var dt = now_ms() - self.tot_start_ms
    if self.tot_stage == 1
      if dt >= 12000
        self.tot_mode = false
        self.tot_stage = 0
        self.start_ms = now_ms()
        return
      end
      var p = (dt / 400) % 2
      text(1, 6, "<TRICK", p == 0 ? 0xBB55FF : 0x7722BB)
      var tr_w = text_ink_width("TREAT>")
      text(52 - tr_w - 1, 6, "TREAT>", p == 1 ? 0xFF8811 : 0xCC5500)
      var sub = "PICK A SIDE!"
      text((52 - text_ink_width(sub)) / 2, 14, sub, 0x55FF44)
      return
    end

    if dt < 1200
      if self.tot_is_treat
        # Candy shower celebration!
        var cols = [0xFF55CC, 0xFFCC22, 0x55FF44, 0x33DDFF, 0xFF6600]
        for i : 0 .. 11
          var cx = 2 + ((i * 11 + (dt / 90)) % 48)
          var cy = ((dt / 75) + i * 3) % 16
          self.px(cx, cy, cols[i % 5])
          self.px(cx + 1, cy, cols[(i + 2) % 5])
        end
        var hdr = "TREAT!"
        text((52 - text_ink_width(hdr)) / 2, 10, hdr, 0xFF55CC)
      else
        # Spooky jump-scare flash (ghost/bat)
        if (dt / 120) % 2 == 0
          rect_fill(0, 0, 52, 16, 0x260838)
        end
        var bx = 22 + (((dt / 80) % 3) - 1) * 3
        rect_fill(bx, 3, 9, 9, self.tot_bg_colors[self.tot_result])
        self.draw_glyph(self.tot_result, bx + 3, 5, self.tot_fg_colors[self.tot_result])
        text(14, 15, "BOO!!", 0x55FF44)
      end
    else
      var msg = self.tot_labels[self.tot_result]
      var mw = text_ink_width(msg)
      var st = dt - 1200
      var sx = 52 - (st / 48)
      var hdr = self.tot_is_treat ? "TREAT!" : "TRICK!"
      var hcol = self.tot_is_treat ? 0xFF55CC : 0x55FF44
      var hx = 13 + (39 - text_ink_width(hdr)) / 2
      if hx < 13 hx = 13 end
      text(hx, 6, hdr, hcol)
      text(sx, 14, msg, self.tot_fg_colors[self.tot_result])
      rect_fill(0, 0, 13, 16, 0x000000)
      rect_fill(2, 3, 9, 9, self.tot_bg_colors[self.tot_result])
      self.draw_glyph(self.tot_result, 5, 5, self.tot_fg_colors[self.tot_result])
      rect_fill(12, 1, 1, 14, 0x3A1655)
      if st >= (mw + width() + 8) * 48
        self.tot_mode = false
        self.tot_stage = 0
        self.start_ms = now_ms()
      end
    end
  end

  def draw_tot_small()
    var dt = now_ms() - self.tot_start_ms
    if self.tot_stage == 1
      if dt >= 12000
        self.tot_mode = false
        self.tot_stage = 0
        self.start_ms = now_ms()
        return
      end
      var q = "<TRICK  OR  TREAT>"
      var total_w = text_ink_width(q) + 32 + 10
      var sx = 32 - ((dt / 50) % total_w)
      text(sx, 6, q, 0xFF8811)
      return
    end

    if dt < 1000
      if self.tot_is_treat
        text(4, 6, "TREAT!", 0xFF55CC)
      else
        text(4, 6, "BOO!!", 0x55FF44)
      end
    else
      var msg = self.tot_labels[self.tot_result]
      var mw = text_ink_width(msg)
      var st = dt - 1000
      var sx = 32 - (st / 52)
      text(sx, 6, msg, self.tot_fg_colors[self.tot_result])
      rect_fill(0, 0, 9, 8, 0x000000)
      rect_fill(1, 1, 7, 7, self.tot_bg_colors[self.tot_result])
      self.draw_glyph(self.tot_result, 3, 2, self.tot_fg_colors[self.tot_result])
      if st >= (mw + 36) * 52
        self.tot_mode = false
        self.tot_stage = 0
        self.start_ms = now_ms()
      end
    end
  end

  def draw()
    clear()
    var is_large = (width() >= 48 && height() >= 16)

    if self.tot_mode
      if is_large
        self.draw_tot_large()
      else
        self.draw_tot_small()
      end
      return
    end

    var elapsed = now_ms() - self.start_ms

    # Countdown mode (Oct 10..30): alternate 10s countdown <-> 10s haunted scene
    if !self.is_halloween && self.days_until >= 1
      if (elapsed / 10000) % 2 == 0
        if is_large
          self.draw_countdown_large(elapsed)
        else
          self.draw_countdown_small(elapsed)
        end
      else
        if is_large
          self.draw_scene_large(elapsed % 10000)
        else
          self.draw_scene_small(elapsed % 10000)
        end
      end
      return
    end

    # Halloween Day: 4.4s full haunted scene -> scrolling jokes
    if elapsed < 4400
      if is_large
        self.draw_scene_large(elapsed)
      else
        self.draw_scene_small(elapsed)
      end
      return
    end

    var scroll_t = elapsed - 4400
    var scroll_done_ms = (self.text_w + width() + 16) * 52
    if scroll_t >= scroll_done_ms
      self.show_count += 1
      self.pick_message()
      self.start_ms = now_ms()
      return
    end

    if is_large
      self.draw_phase2_large(scroll_t)
    else
      var scroll_x = 32 - (scroll_t / 55)
      var txt_col = (self.show_count % 2 == 0) ? 0xFF8811 : 0x55FF44
      text(scroll_x, 6, self.current_text, txt_col)
      rect_fill(0, 0, 8, 8, 0x000000)
      self.draw_pumpkin_small(scroll_t, 0, 1)
    end
  end
end

return Halloween()
