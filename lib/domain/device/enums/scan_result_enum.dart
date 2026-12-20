/// How reading a code with the phone's camera ended: a code was [found], the
/// user closed the camera ([cancelled]), or there is no camera to open
/// ([unavailable]: no permission, no Google Play services yet, a TV, a Mac or
/// the browser).
enum ScanResultEnum { found, cancelled, unavailable }
