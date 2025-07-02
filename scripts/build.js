const fs = require('fs')
const esbuild = require('esbuild')
const { sassPlugin } = require('esbuild-sass-plugin')
const { environmentPlugin } = require('esbuild-plugin-environment');

const cssFilenames = ['application.css', 'application.css.map']

const sassPluginLoadPaths = (process.env.ENABLE_NIIWIN_FRONTEND_DEV) ? [
  './node_modules',
  './app/assets/stylesheets',
  '../niiwin/node_modules'
] : [
  './node_modules',
  './app/assets/stylesheets'
]  
const options = {
  bundle: true,
  entryPoints: ['./app/javascript/application.js'],
  format: 'iife',
  outfile: './app/assets/builds/application.js',
  plugins: [
    sassPlugin({ loadPaths: sassPluginLoadPaths }),
    {
      name: 'niiwin-build-plugin',
      setup ({ onStart, onEnd }) {
        let start

        onStart(() => {
          start = Date.now()
        })

        onEnd(() => {
          console.log(`Build finished in ${Date.now() - start}ms`)
          for (const filename of cssFilenames) {
            if (fs.existsSync(`./app/assets/builds/${filename}`)) {
              fs.renameSync(
                `./app/assets/builds/${filename}`,
                `./app/assets/builds/${filename.replace('application', 'application.package')}`
              )
            }
          }
        })
      }
    },
    // Makes specific environment variables available to the frontend code
    environmentPlugin(['ENABLE_NIIWIN_FRONTEND_DEV'])
  ],
  publicPath: '/assets',
  sourcemap: true,
  target: ['es6']
}

async function run () {
  const isWatchEnabled = process.argv.includes('--watch')
  if (isWatchEnabled) {
    const ctx = await esbuild.context(options)
    await ctx.watch()
  } else {
    await esbuild.build(options)
  }
}

run().catch((e) => {
  console.error(e)
  process.exit(1)
})
