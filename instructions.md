# Manyfold

## Documentation

- [Your first library](https://manyfold.app/get-started/libraries.html) — how libraries store files.
- [Uploading models](https://manyfold.app/manual/uploading.html) — add a model and its parts.
- [Supported formats](https://manyfold.app/manual/supported_formats.html) — check which files you can preview.
- [Security](https://manyfold.app/sysadmin/security.html) — manage access to a shared library.

## What you get on StartOS

Open **Manyfold** to browse models, preview parts and organize collections. Your server stores the files and the catalog. The **Models** library is ready to use. Sign-ups and federation start off.

## Getting set up

1. Leave Manyfold stopped. In **Actions**, run **Set admin password**. Save the email and password in your password manager. The action shows the password only once.
2. Start Manyfold. When **Model library** is ready, open **Manyfold** from StartOS and sign in with the saved email and password.
3. Upload a model. Choose a file such as an STL, give the model a name and check who can see it before saving. You can upload several parts together.
4. Open the model and select a part to preview it. Large models can take a while to process.
5. Include Manyfold in your StartOS backups. Let uploads and background jobs finish before starting a backup.

## Managing access

Use a separate account for each person. Check the visibility of each model before sharing the service address. Anyone with access to a public model may be able to download its files.

If you lose the original administrator password, stop Manyfold and run **Set admin password** again. This replaces that password. Save the new one and restart the service. This package does not configure email delivery.

If you change the HTTPS address, run **Set primary URL** so links point to the correct address. Manyfold restarts when the address changes.
