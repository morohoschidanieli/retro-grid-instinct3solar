import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RetroGridApp extends Application.AppBase {
    var mView = null;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        mView = new RetroGridView();
        return [mView, new RetroGridDelegate(mView)];
    }

    // Meniul de setari de pe ceas (Personalizare la alegerea fetei)
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [Settings.buildMain(), new SettingsMainDelegate()];
    }

    // Setari schimbate din aplicatia Connect IQ de pe telefon
    function onSettingsChanged() as Void {
        refresh();
    }

    function refresh() {
        if (mView != null) {
            mView.loadSettings();
        }
        WatchUi.requestUpdate();
    }
}
