### Fixed
- **Days around a daylight-saving change counted wrong.** Several places took a
  day to be 24 hours, so on the 25-hour day in autumn the day plan rejected a
  block in its last hour, charts listed that day twice and dropped the last day
  of the range, and habit and measurement ranges ended an hour early; in spring
  they ran an hour into the next day. Days now step by the calendar.
- **The habit heatmap could disagree with the habit list.** When a day held two
  completions written within one second, written on devices in different time
  zones, or recorded on two days that fall on one day after travelling, the
  heatmap could show a different outcome from the list and the goals. Both now
  settle a day by the same rule.
- **An agent's time entry at an hour daylight saving skips was moved an hour.**
  A start such as 02:30 on the night the clocks go forward became 03:30; it is
  now refused like any other invalid time.
