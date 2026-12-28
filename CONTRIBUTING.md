# Contributing

Cantapp is maintained by one person. Bug reports are the most useful
contribution, above all about a songbook it did not read well.

## Reporting a problem

Open an [issue](https://github.com/giovamuge/cantapp/issues/new/choose), in
English or Italian.

**Do not attach songbooks or lyrics that are not yours.** Issues are public and
most songs are under copyright. Rewrite the page with invented words and keep the
layout: that is what Cantapp reads. Report a vulnerability privately instead, as
[SECURITY.md](SECURITY.md) explains.

## Changing the code

1. For anything larger than a small fix, open an issue first, so we agree on it
   before you spend the time.
2. Read [Development](README.md#development) to run the project and see how it is
   organised.
3. Branch from `master`, and add a test for the behaviour you change.
4. Run the checks, the same that run on every pull request:

   ```sh
   tool/check.sh
   ```

5. Open a pull request against `master`.

Songs in tests and screenshots are always invented.

## Licence

The project is source-available under the [Functional Source License](LICENSE.md),
and contributions are accepted under the same terms.
