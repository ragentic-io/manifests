// If you want to use Phoenix channels, run `mix help phx.gen.channel`
// to get started and then uncomment the line below.
// import "./user_socket.js"

// You can include dependencies in two ways.
//
// The simplest option is to put them in assets/vendor and
// import them using relative paths:
//
//     import "../vendor/some-package.js"
//
// Alternatively, you can `npm install some-package --prefix assets` and import
// them using a path starting with the package name:
//
//     import "some-package"
//
// If you have dependencies that try to import CSS, esbuild will generate a separate `app.css` file.
// To load it, simply add a second `<link>` to your `root.html.heex` file.

// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/manifests"
import {hooks as cinderHooks} from "phoenix-colocated/cinder"
import topbar from "../vendor/topbar"
import FaroSdk from "../vendor/faro-web-sdk"

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...cinderHooks, ...colocatedHooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#5b5bd6"}, shadowColor: "rgba(0, 0, 0, .2)"})
// Copy buttons: <button data-copy="..." phx-click={JS.dispatch("manifests:copy")}>.
// "Copied" shows on the button for a moment, and is said to a screen reader.
window.addEventListener("manifests:copy", e => {
  const button = e.target.closest("[data-copy]")
  if (!button) return
  navigator.clipboard.writeText(button.dataset.copy).then(() => {
    const status = button.querySelector("[data-copied-status]")
    button.setAttribute("data-copied", "")
    if (status) status.textContent = "Copied"
    setTimeout(() => {
      button.removeAttribute("data-copied")
      if (status) status.textContent = ""
    }, 1600)
  })
})

window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()

// Browser telemetry (FaroController): page views, web vitals, JS errors and a
// per-tab session id, sent to this origin's /faro/collect. Only when the
// server names a collector (<meta name="faro-url">); no cookies (the session
// id is in sessionStorage); nothing when the browser asks not to be tracked.
const faroUrl = document.querySelector("meta[name='faro-url']")?.content
const optedOut = navigator.doNotTrack === "1" || window.doNotTrack === "1" || navigator.globalPrivacyControl === true
if (faroUrl && !optedOut) {
  try {
    const faro = FaroSdk.initializeFaro({
      url: faroUrl,
      app: {name: location.hostname, environment: "production"},
      sessionTracking: {enabled: true, persistent: false},
      trackResources: false,
      instrumentations: FaroSdk.getWebInstrumentations({captureConsole: false}),
    })
    const pageView = () => {
      faro.api.setView({name: location.pathname})
      faro.api.pushEvent("page_view", {path: location.pathname, referrer: document.referrer || ""})
    }
    pageView()
    // LiveView navigation changes the page without a load
    let lastPath = location.pathname
    window.addEventListener("phx:page-loading-stop", () => {
      if (location.pathname !== lastPath) {
        lastPath = location.pathname
        pageView()
      }
    })
  } catch (e) {
    // telemetry never breaks the page
  }
}

// expose liveSocket on window for web console debug logs and latency simulation:
// >> liveSocket.enableDebug()
// >> liveSocket.enableLatencySim(1000)  // enabled for duration of browser session
// >> liveSocket.disableLatencySim()
window.liveSocket = liveSocket

// The lines below enable quality of life phoenix_live_reload
// development features:
//
//     1. stream server logs to the browser console
//     2. click on elements to jump to their definitions in your code editor
//
if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    // Enable server log streaming to client.
    // Disable with reloader.disableServerLogs()
    reloader.enableServerLogs()

    // Open configured PLUG_EDITOR at file:line of the clicked element's HEEx component
    //
    //   * click with "c" key pressed to open at caller location
    //   * click with "d" key pressed to open at function component definition location
    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}
