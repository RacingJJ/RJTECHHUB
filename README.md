# RJ Tech Hub

A responsive software discovery hub for GitHub Pages, with **RJ Tech Accounts** sign-up/sign-in, project likes, and download counters.

## Publish with GitHub Pages

1. Open **Settings → Pages** in this repository.
2. Choose **Deploy from a branch**, select `main` and `/(root)`, then Save.
3. Your site will publish at the GitHub Pages URL shown there.

## Enable RJ Tech Accounts + cloud likes

The interface works as a static catalog immediately. Real accounts and cross-device likes require a Supabase project.

1. Create a Supabase project.
2. In **SQL Editor**, run all of `supabase-schema.sql`.
3. In **Project Settings → API**, copy the Project URL and the **publishable/anon key**.
4. Open `index.html` and set `SUPABASE_URL` and `SUPABASE_ANON_KEY` near the bottom.
5. Commit the changes and reload the Pages site.

Only use the public anon/publishable key in the browser. **Never add a service_role key, database password, or other secret to this repository.** Configure email confirmation and password/security settings in Supabase Auth.

## Add a project

Edit the `projects` array in `index.html`. Each entry uses:

```js
{
  id: "unique-project-id",
  name: "Project name",
  category: "Apps", // Apps, Games, or Tools
  icon: "✦",
  tag: "RJ Original",
  description: "A short description.",
  url: "https://github.com/owner/repository",
  likes: 0,
  downloads: 0
}
```

Also insert its ID into `public.rjth_projects` in Supabase so cloud counters can track it.

## Notes

- Likes require a signed-in RJ Tech Account. Without Supabase configured, the UI shows a setup message instead of pretending accounts are active.
- The download button opens the project's official link; counters record clicks, not completed installs.
- GitHub Pages is static hosting. Supabase provides the secure account/database backend.
