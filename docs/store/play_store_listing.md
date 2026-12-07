# Google Play Store Listing Draft — Points Table

> Prepared for Google Play Developer Programme Policy compliance: no third-party trademarks, no keyword stuffing, no unverified claims, and 100% accurate offline data-safety disclosures.

## Store Listing Fields

### App Name (30 chars max — currently 12 chars)
```text
Points Table
```

### Short Description (80 chars max — currently 69 chars)
```text
Offline league tables, match scores, top scorers & knockout brackets.
```

### Full Description (4000 chars max)
```text
Points Table helps you organize local leagues, cups, and head-to-head tournaments completely offline — with automatic standings, tie-breakers, match scorekeeping, goal & assist leaders, and knockout brackets stored directly on your device.

Whether you run weekend football competitions, couch co-op tournaments, fighting or wrestling 1v1 brackets, or your own custom tabletop and sports matchups, Points Table keeps every fixture, result, and statistic organized without requiring an account or internet connection.

Key features:
• Flexible Tournament Formats — Run round-robin leagues, single-elimination knockout brackets, or hybrid group stage + knockout competitions.
• Multiple Sport & Game Presets — Built-in presets for Football (team squads with goal & assist tracking), Football (Digital) 1v1, Fighting 1v1, Wrestling 1v1, plus a Custom 1v1 mode where you choose the game title and scoring unit.
• Live & Final Match Scorekeeper — Update live scores match by match, adjust match status, record per-player goals and assists in team competitions, and save official results atomically.
• Deterministic Points Table & Tie-Breakers — Standings automatically compute Played, Won, Drawn, Lost, Goals For/Against, Goal Difference, Points, Win %, and recent Form badges using configurable tie-break rules.
• Knockout Bracket Progression — Advance winners automatically through Play-In, Round of 16, Quarter-finals, Semi-finals, Third-Place Play-off, and Final fixtures.
• Local Player & Team Directory — Reuse saved players across competitions, customize per-competition team or club labels, and archive players safely without losing historical match stats.
• Offline JSON Backup & Restore — Export and restore your local database anytime as a portable JSON backup file on your device.

100% Private & Offline-First:
Points Table works without sign-in, servers, ads, or analytics trackers. All competitions, players, and match histories stay in local app storage on your device.
```

---

## Play Console Metadata & Declarations Checklist

- **Package / Application ID**: `com.rishiqwerty.points_table`
- **App Category**: Sports (or Tools / Entertainment — Sports is the clearest match)
- **App Access**: All functionality available without login or special access
- **Ads Declaration**: No, my app does not contain ads
- **Data Safety**:
  - Does your app collect or share any of the required user data types? **No**
  - All data stays locally on-device in SQLite; optional JSON backups are exported by the user directly
- **Privacy Policy URL**:
  `https://rishiqwerty.github.io/leaderboard-app/privacy-policy.html` (or `https://rishiqwerty.github.io/leaderboard-app/`)
- **Target Audience & Content**: Designed for general audiences (13+ / All Ages appropriate, no gambling, no real-money prizes, no user-generated public feeds)

---

## Closed / Internal Beta Release Notes (`en-US`, 500 chars max)
```text
Initial beta release of Points Table (v1.0.0):
• Offline leagues, knockout brackets, and group stage + knockout tournaments
• Support for Football squads (goals & assists), Football (Digital), Fighting 1v1, Wrestling 1v1, and Custom 1v1 games
• Deterministic standings, tie-breakers, and recent form tracking
• Local player directory, quick match scorekeeper, and JSON backup export/restore
```
