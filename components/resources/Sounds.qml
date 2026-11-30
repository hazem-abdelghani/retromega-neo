import QtQuick 2.15
import QtMultimedia 5.9

Item {
    function back() { buzz(25); if (settings.get('navSounds')) backSound.play(); }
    function forward() { buzz(25); if (settings.get('navSounds')) forwardSound.play(); }
    function nav() { buzz(12); if (settings.get('navSounds')) navSound.play(); }
    function launch() { buzz(60); if (settings.get('navSounds')) launchSound.play(); }
    function start() { if (settings.get('navSounds')) startSound.play(); }

    // Tactile Feedback: a short vibration where the device supports it.
    // QtFeedback is created at run time inside a try, because it is not
    // part of every Pegasus build and a plain import would stop the whole
    // theme from loading where it is missing. Without it this does nothing.
    property var haptic: null;
    property bool hapticsTried: false;

    function buzz(milliseconds) {
        if (!theme.haptics) return;

        if (!hapticsTried) {
            hapticsTried = true;

            try {
                haptic = Qt.createQmlObject(
                    'import QtQuick 2.15; import QtFeedback 5.0; HapticsEffect { intensity: 1.0; attackIntensity: 0.0; }',
                    sounds, 'haptics');
            } catch (e) {
                haptic = null;
            }
        }

        if (haptic === null) return;

        haptic.duration = milliseconds;
        haptic.start();
    }

    SoundEffect {
        id: backSound;
        source: '../../assets/sound/back.wav';
        // Volume Level scales every sound
        volume: Math.min(1, 0.5 * theme.volumeScale);
    }

    SoundEffect {
        id: forwardSound;
        source: '../../assets/sound/forward.wav';
        // Volume Level scales every sound
        volume: Math.min(1, 0.5 * theme.volumeScale);
    }

    SoundEffect {
        id: navSound;
        source: '../../assets/sound/click.wav';
        // Volume Level scales every sound
        volume: Math.min(1, 1.0 * theme.volumeScale);
    }

    SoundEffect {
        id: launchSound;
        source: '../../assets/sound/launch.wav';
        // Volume Level scales every sound
        volume: Math.min(1, 0.35 * theme.volumeScale);
    }

    SoundEffect {
        id: startSound;
        source: '../../assets/sound/start.wav';
        // Volume Level scales every sound
        volume: Math.min(1, 0.35 * theme.volumeScale);
    }
}
