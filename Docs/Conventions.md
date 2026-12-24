# Coding Standards

## SQL geography

Since PostGIS is not allowed (check the subject), use the Haversine formula inside SQL to calculate distance:

```sql
(6371 * acos(cos(radians($lat)) * cos(radians(latitude)) * cos(radians(longitude) - radians($lon)) + sin(radians($lat)) * sin(radians(latitude)))) AS distance
```

## Repository pattern

Do not write SQL inside routes.

- Bad: `app.get('/users', (req, res) => db.query('SELECT...'))`
- Good: `app.get('/users', UserController.getAll)` → `UserModel.findAll()` → `DB.query()`

## Mobile-friendly layout

The subject requires the layout to be acceptable on small screens.

- Use CSS Grid or Flexbox.
- Test with the Chrome DevTools "iPhone SE" preset.
- Use a hamburger menu for the header.

## No ORM

Joins are the main challenge. When fetching a user with their tags you get multiple rows (one per tag).

Use `array_agg` in PostgreSQL to collapse tags into one row:

```sql
SELECT u.*, array_agg(t.tag_name) AS tags
FROM users u
JOIN user_tags ut ON ut.user_id = u.id
JOIN tags t ON t.id = ut.tag_id
GROUP BY u.id;
```

## Validation and errors

- Validate every mutating request with Zod before reaching the database; return `400` on failure.
- Use parameterized queries only (`$1`, `$2`, ...); never interpolate values into SQL strings.
- Return generic errors in production; never expose stack traces to clients.
- See `SECURITY.md` for authentication, upload, and disclosure requirements.
