// Load all the controllers within this directory and all subdirectories.
// Controller files must be named *_controller.js.
// import DropdownController from "./dropdown_controller";
import { Application } from '@hotwired/stimulus'
import('@niiwin/core').then(startApplication)

function startApplication({registerNiiwinControllers}) {
  const application = Application.start()
  // Import and register all Niiwin Stimulus controllers (first)
  registerNiiwinControllers(application)
  // Load this app's controllers (second, in case they override Niiwin controllers)
  // application.register("dropdown", DropdownController)
}