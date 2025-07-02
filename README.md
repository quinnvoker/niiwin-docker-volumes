# MyApp

Add a brief description of this project.

## Setting up the Development Environment

Follow the instructions here to set up the dockerized development environment.

https://animikii.atlassian.net/wiki/spaces/Niiwin/pages/2065596419/How+to+Create+a+New+App+in+Development

## Setting up the Development Environment on Bare Metal

We recommend using the dockerized setup, but for legacy reasons, here are instructions for how to set up
the app on bare metal.

### Prerequisites

You'll need to make sure you have the following installed to continue setting up your development environment:

- A Ruby version manager/switcher (rbenv, rvm, chruby, asdf, etc.)
- Node.js (14.21.3+)
- Yarn (1.22.0+)
- Postgresql (9.6+)
- **Optional:** The [1Password CLI](https://support.1password.com/command-line-getting-started/)<sup>[1](#op-instructions)</sup>

### Setup

This assumes you have `rbenv` installed, though another Ruby version manager may also work. In the project root:

1. Install Ruby and dependencies

   Check that rbenv is installed, Set global ruby version to 3.2.2

   ```console
   rbenv versions
   rbenv global 3.2.2
   ```

   Make sure you are in this project's directory, then:

   ```console
   rbenv install
   bundle install
   yarn install
   ```

2. Activate the repository-level shared `.gitconfig`

   This allows all devs to share git settings (such as commits to automatically ignore when blaming) for the project.

   ```console
   git config --local include.path ../.gitconfig
   ```

3. Download master encryption key for this app

   - Method 1 (automated Rake task):

     If you don't already have it, (check with `which op`), install the [1Password CLI](https://support.1password.com/command-line-getting-started/#set-up-the-command-line-tool) and do the [first-time signin](https://support.1password.com/command-line-getting-started/#get-started-with-the-command-line-tool)<sup>[1](#op-instructions)</sup>, then run:

     ```console
     bin/rails akii:master_key:download
     ```

   - Method 2 (manual copy):

     Search for "MyApp" in the 1Password desktop client, download the file in that entry, and move it to `config/master.key`

4. Create the databases

   ```console
   bin/rails db:setup
   ```

5. Seed the database with Niiwin seeds

   ```console
   bin/rails niiwin:seed
   ```

## Developing in Niiwin

In a Niiwin app, much of the development work is done in the browser, interacting with the running Niiwin App itself. You start the server the way you would start any Rails app server:

```console
./bin/dev
```

In a browser, visit [http://localhost:8000](http://localhost:8000), and log in with the _expert app developer_ credentials:

- Email: **software-developer@niiwin.dev**
- Password: **niiwin**

---

## Footnotes

<a name="op-instructions"><sup>1</sup></a> Follow the instructions for [setting up the command line tool](https://support.1password.com/command-line-getting-started/#set-up-the-command-line-tool) and then run the following command:

```console
op signin animikii.1password.com < your Animikii email address >
```

You will be prompted for your [Secret Key](https://support.1password.com/secret-key/#mac) and Master Password (and possibly other credentials, depending on your security settings like 2FA). You'll only need to do this once.
