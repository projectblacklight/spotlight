spotlight
=========

![CI](https://github.com/projectblacklight/spotlight/workflows/CI/badge.svg) | [![Gem Version](https://badge.fury.io/rb/blacklight-spotlight.png)](http://badge.fury.io/rb/blacklight-spotlight) | [Release Notes](https://github.com/projectblacklight/spotlight/releases) | [Design Documents](https://github.com/projectblacklight/spotlight/releases/tag/v0.0.0)

Spotlight is open source software that enables librarians, curators, and other content experts to easily build feature-rich websites that showcase collections and objects from a digital repository, uploaded items, or a combination of the two. Spotlight is a Ruby on Rails engine that extends [Blacklight](https://github.com/projectblacklight/blacklight), which provides a basic discovery interface for searching an Apache Solr index.

In addition to the information found below, you can read more about what Spotlight is, our motivations for creating it, and how to configure it in the [wiki pages](https://github.com/projectblacklight/spotlight/wiki). You might also want to take a look at our demo videos, especially the [tour of a completed Spotlight exhibit](https://www.youtube.com/watch?v=_A7vTbbiF4g) and the walkthrough of [building an exhibit with Spotlight](https://www.youtube.com/watch?v=qPJtgajJ4ic).

If you have questions or are interested in contributing, please reach out to the [Spotlight Community](#spotlight-community)

## Requirements

- [Ruby](https://www.ruby-lang.org/) 3.3+
- [Ruby on Rails](https://rubyonrails.org/) 7.1+
- Java (11 or greater) *for Solr*
- [ImageMagick](http://www.imagemagick.org/script/index.php) if using riiif (current default for `config.iiif_service`)
  - See [riiif](https://github.com/sul-dlss/riiif) configuration instructions for alternatives to ImageMagick (ex. libvips)
  - May also be needed if adding custom [carrierwave](https://github.com/carrierwaveuploader/carrierwave) uploaders to Spotlight


## Installation

The following installation instructions are for setting up a new instance of Spotlight. To set up an environment for Spotlight development, see [Developing Spotlight](#developing-spotlight).

To bootstrap a new Rails application using [importmap-rails](https://github.com/rails/importmap-rails):

```
$ SKIP_TRANSLATION=1 rails new app-name -m https://raw.githubusercontent.com/projectblacklight/spotlight/main/template.rb -a propshaft --css bootstrap
```

or using [jsbundling-rails](https://github.com/rails/jsbundling-rails) with [esbuild](https://esbuild.github.io/):

```
$ SKIP_TRANSLATION=1 rails new app-name -m https://raw.githubusercontent.com/projectblacklight/spotlight/main/template.rb -a propshaft -j esbuild --css bootstrap
```

or from an existing Rails application:

```
$ SKIP_TRANSLATION=1 rails app:template LOCATION=https://raw.githubusercontent.com/projectblacklight/spotlight/main/template.rb
```

*During this process you will be prompted to enter an initial administrator email and password (this is a super-admin that can administer any exhibit in the installation).* If you choose not to create one, the first user will be given administrative privileges.

Change directories to your new application:

```
$ cd app-name
```

Run the database migrations:

```
$ SKIP_TRANSLATION=1 rake db:migrate
```

Start Solr (possibly using `solr_wrapper` in development or testing):

```
$ solr_wrapper
```

and the Rails development server:

```
$ bin/dev
```

Go to http://localhost:3000 in your browser.

## Configuration

### Default ActionMailer configuration

Spotlight introduces functionality that depends on being able to send emails to exhibit curators and contacts. Be sure to configure your application's environments appropriately (see the Rails Guide for [Action Mailer Configuration](https://guides.rubyonrails.org/v7.2/action_mailer_basics.html#action-mailer-configuration)).

### Cleaning up job trackers

Spotlight records a `Spotlight::JobTracker` row for each background job it runs (reindexing, CSV uploads, bulk updates, and so on) so curators can see the job's progress. These rows are never removed automatically, so the `spotlight_job_trackers` table grows over time.

`Spotlight::CleanupJobTrackersJob` deletes completed job trackers that were last updated longer ago than `Spotlight::Engine.config.reindex_progress_window` (one hour by default). Failed and in-progress job trackers are kept. Spotlight does not enqueue this job itself, so schedule it to run periodically (for example, daily) with whatever scheduler your application uses.

With [Solid Queue](https://github.com/rails/solid_queue), add it to `config/recurring.yml`:

```yaml
production:
  cleanup_job_trackers:
    class: Spotlight::CleanupJobTrackersJob
    schedule: every day at 3am
```

Or, with cron:

```sh
0 3 * * * cd /path/to/app && bin/rails runner -e production 'Spotlight::CleanupJobTrackersJob.perform_later'
```

See the [Spotlight wiki](https://github.com/projectblacklight/spotlight/wiki) for more detailed information on configuring Spotlight.

## Translations

Spotlight ships with [`i18n-tasks`](https://github.com/glebm/i18n-tasks) to help manage translations. To run a translation health check:

```sh
bundle exec i18n-tasks health
```

See [developer-facing instructions for enabling translation](https://github.com/projectblacklight/spotlight/wiki/Translations) on the wiki.

## Updating the JavaScript bundle

The JavaScript is built by npm from sources in `app/javascript` into a bundle
in `app/assets/javascripts/spotlight/spotlight.js`. This file should not be edited
by hand as any changes would be overwritten.  When any of the JavaScript
components in the gem are changed, this bundle should be rebuilt with the
following steps:
1. [Install npm](https://www.npmjs.com/get-npm)
2. Run `npm install` to download dependencies
3. Run `npm run prepare` to build the bundle
4. If you are releasing a new version of the gem, follow the release instructions below.

The stylesheets are built the same way: `npm run prepare` (or `npm run build:css` on its own)
bundles the plain CSS in `app/assets/stylesheets/spotlight`, starting from `build.css`, together
with sir-trevor's stylesheet into `app/assets/builds/spotlight.css`. Rebuild it after changing
any of the stylesheets, and don't edit the built file by hand.

## Releasing a new version and publishing the JavaScript

You only need to update `package.json` and prepare/publish the JavaScript package for npm if there are changes to the JavaScript.
1. Edit `version.rb` and `package.json` to set the new version
2. Run `npm run prepare` to build the JavaScript bundle
3. Run `npm i --package-lock-only` to update the version in `package-lock.json`
4. Commit the changes e.g. `git commit -am "Bump version to X.X.X"`
5. Push the release to rubygems and GitHub: `bundle exec rake release`
6. Log in to npm: `npm login`
7. You can test the release by running `npm publish --dry-run`. Check the console output to make sure the version number looks correct.
8. Run `npm publish` to push the JavaScript package to https://npmjs.org/package/spotlight-frontend

For a prerelease (e.g. `6.0.0.rc1` in `version.rb` and `6.0.0-rc.1` in `package.json`), publish with `npm publish --tag next` so the `latest` tag stays on the current stable release.

For a release from a backport branch (e.g. `release-5.x`), publish with `npm publish --tag release-5.x` so it doesn't replace the `latest` tag.

See [Updating the JavaScript bundle](#updating-the-javascript-bundle) above for more details.

## Developing Spotlight

### Branches

* The `main` branch is for development of the 6.x series.
* The `5.x` series is on the [release-5.x](https://github.com/projectblacklight/spotlight/tree/release-5.x) branch for backports of features and bug fixes.
* The `4.x` series is on the [release-4.x](https://github.com/projectblacklight/spotlight/tree/release-4.x) branch for backports of features and bug fixes.

### Tooling

* Spotlight is a Rails engine and needs to be used in the context of a Rails application. We use [engine_cart](https://github.com/cbeer/engine_cart) to create an internal test application at `.internal_test_app/`. 
* Spotlight relies on Solr for its integration tests and to run a development instance. [solr_wrapper](https://github.com/cbeer/solr_wrapper) allows us to provide terse commands for development and testing. For more granular control, you can run Solr in Docker, then execute services and processes individually.
* Spotlight's `rake spotlight:server` and `rake ci` tasks use engine_cart and Solr automatically, but you can refer to [engine_cart](https://github.com/cbeer/engine_cart) and [solr_wrapper](https://github.com/cbeer/solr_wrapper) documentation to work with these tools outside of those rake tasks.

### Initial setup

1. Install the [requirements above](#requirements). Note: You do not need to install Java if you plan to run Solr in Docker. 
2. Clone the spotlight repository locally and `cd` into it.
3. Install the Ruby gems used by spotlight: `bundle install`.

Note: if your system is confused by conflicting gem versions, you may need to add "bundle exec" to the beginning of each command below, e.g. `bundle exec rake engine_cart:generate`. This ensures that the command is run in the context of bundler's gem version management.

### Run a development server

After following one of the instructions below, visit http://localhost:3000. A Solr instance will be running on port 8983. The setup creates a sample exhibit at http://localhost:3000/spotlight/sample with an image masthead, feature and about pages, a browse category, tagged and private items, and a contact email for the feedback form. When using importmap (the default configuration), JavaScript changes in development should not require [bundling](#updating-the-javascript-bundle) or a server restart.

#### With solr_wrapper

The following rake task will build a Spotlight-based application, start Solr with solr_wrapper, and run the built-in rails server. In the process, you will be prompted to create an admin user and password.

```sh
rake spotlight:server
```

Alternatively, you can use [individual commands](#individual-commands) to start Solr separately and set everything else up.

```sh
solr_wrapper # Run in separate tab
rake engine_cart:generate
rake spotlight:fixtures
cd .internal_test_app
bin/rails spotlight:initialize
bin/rails spotlight_test:seed_exhibit
bin/dev
```

#### With Docker

The following will run Solr in Docker and then use individual commands to set up a running development server.

```sh
docker compose up -d
rake engine_cart:generate
rake spotlight:fixtures
cd .internal_test_app
rake spotlight:seed_admin_user
bin/rails spotlight_test:seed_exhibit
bin/dev
```

### Run tests

#### With solr_wrapper

The following rake task will build a Spotlight-based application, start Solr, run the tests, and then shut down Solr when the tests are finished. Solr should not be running already when you run this.
```sh
rake
```

#### With Docker (or solr_wrapper, if Solr is started separately)

If you're using Solr on Docker, run `docker compose up -d` to start Solr if you haven't already. Once you have Solr running (either on Docker or with solr_wrapper), run the tests using the following commands:
```sh
rake engine_cart:generate
rake spotlight:fixtures
cd .internal_test_app && rake spec:prepare && cd - # not needed if you ran the dev server
rspec
```

Using rspec directly allows you to run individual test files / lines.

The `spec:prepare` task generates css assets for use by the tests. You can delete these assets with `rake assets:clobber`.

Once you are set up, you can also run `rubocop` to enforce consistent coding style.

#### External IIIF resources in JavaScript feature specs

JavaScript feature specs run in a real browser, so WebMock can't intercept the requests it makes. To keep these specs from depending on external IIIF servers:

* The test browser doesn't load images.
* IIIF manifests are served from fixtures. When a document has a fixture at `spec/fixtures/iiif_manifests/<document_id>.json`, its autocomplete response points at that fixture instead of the live manifest (see `spec/support/iiif_manifest_fixtures.rb`). If a JavaScript spec selects a document that loads its manifest, add a fixture by saving the manifest from the document's `iiif_manifest_url_ssi` URL.

IIIF image `info.json` requests, such as the ones the cropper makes, still go to the image server named in the manifest.


### Individual commands

#### Using solr_wrapper

Start Solr with solr_wrapper: 
```
solr_wrapper
```
Reset Solr using solr_wrapper to a pristine state (e.g. remove Solr docs, core, etc.):
```
solr_wrapper clean
```
Note: Sometimes solr doesn't shut down properly.  You can check by seeing if solr is running:
```
ps -eaf | grep solr
```

#### Using test fixtures

Add fixture data to Solr:
```
rake spotlight:fixtures
```
Delete an existing solr index:
```
rails c
> Blacklight.default_index.connection.delete_by_query "*:*"
> Blacklight.default_index.connection.commit
```

#### Generating and running the test app

Build the test app: 
```
rake engine_cart:generate
```
From `.internal_test_app`, create the initial admin user:

*With [default credentials](https://github.com/projectblacklight/spotlight/blob/9acd4bf5d4f2806b6e76aa03c31176ea5f6943de/lib/tasks/spotlight_tasks.rake#L20-L21)*
```
rake spotlight:seed_admin_user
```
*With user-provided credentials*
```
bin/rails spotlight:initialize
```
From `.internal_test_app`, start Rails to run the test app:
```
bin/dev
```
From the project root, delete the test app (if you want to regenerate from scratch):
```
$ rake engine_cart:clean
```

### Core Architecture

A brief orientation to this codebase

#### Key Concepts & Models
- **Exhibits (`Spotlight::Exhibit`):** The primary organizational container for exhibits.
- **Pages (`Spotlight::Page` / `Spotlight::HomePage`):** Curated pages inside an exhibit. It uses Sir Trevor for rich text block editing.
- **Custom Fields (`Spotlight::CustomField`):** Admin-defined fields added to exhibit items (e.g., multivalued text fields, read-only metadata fields).
- **Sidecars (`Spotlight::SolrDocumentSidecar`):** Database-backed extensions to Solr documents, allowing exhibit-specific metadata to persist locally.
- **Resources (`Spotlight::Resource`):** External or uploaded content that gets converted into Solr documents.

#### Frontend Asset Structure
- **Source JavaScript:** Resides in `app/javascript/spotlight/` (e.g., admin widgets, custom field behaviors).
- **Core Orchestration:** `app/javascript/spotlight/index.js` listens to page loads and instantiates class components (e.g., `new AddAnother().connect()`).
- **Standard:** Spotlight prefers standard, modern JavaScript (ES6+) and does not depend on jQuery.

## Spotlight Community

See [Contributing to Spotlight](/CONTRIBUTING.md) for general information about participation in the Spotlight community.

### Where to find us

- Join us on the [code4lib Slack](https://code4lib.org/irc)
  - **#spotlight-development** - a developer-focused channel for Spotlight
  - **#blacklight** - a developer-focused channel for discussing implementation, customization, and other software concerns in the larger [Blacklight community](http://projectblacklight.org/)
  - **#spotlight-service** - a service-focused channel for people who support exhibit-builders at institutions already using Spotlight
- Google Groups
  - [Blacklight Development Google group](https://groups.google.com/forum/#!forum/blacklight-development)
  - [Spotlight Community Group](https://groups.google.com/forum/#!forum/spotlight-community) (equivalent to #spotlight-service)
