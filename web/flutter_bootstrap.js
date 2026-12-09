{{flutter_js}}
{{flutter_build_config}}

// Remove the logo shown while the engine loads, once the board can draw.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    const boot = document.getElementById('boot');
    if (boot) boot.remove();
    await appRunner.runApp();
  },
});
