import os, sys, configparser, tempfile
from pathlib import Path
os.chdir(Path(__file__).resolve().parents[1])
os.environ['QT_QPA_PLATFORM']='offscreen'
os.environ['QT_QUICK_BACKEND']='software'
os.environ['QML_XHR_ALLOW_FILE_READ']='1'
from PySide6.QtCore import QObject, Signal, Slot, Property, QUrl, QTimer, QAbstractListModel, Qt
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest
class Model(QAbstractListModel):
 def __init__(self, names): super().__init__(); self.names=names
 def rowCount(self, parent=None): return len(self.names)
 def roleNames(self): return {256:b'name'}
 def data(self, idx, role): return self.names[idx.row()] if role==256 else None
 @Property(int, constant=True)
 def count(self): return len(self.names)
 @Property(int, constant=True)
 def lastIndex(self): return 0
class Sddm(QObject):
 loginFailed=Signal(); loginSucceeded=Signal()
 @Slot(str,str,int)
 def login(self,u,p,s): self.called=(u,p,s); self.loginFailed.emit()
 @Slot()
 def suspend(self): pass
 @Slot()
 def reboot(self): self.rebooted=True
 @Slot()
 def powerOff(self): self.poweredOff=True
class Keyboard(QObject):
 changed=Signal()
 def __init__(self): super().__init__(); self.index=0
 @Property('QVariantList', constant=True)
 def layouts(self): return [{'shortName':'us','longName':'English (US)'},{'shortName':'de','longName':'German'}]
 @Property(bool, constant=True)
 def enabled(self): return True
 @Property(int, notify=changed)
 def currentLayout(self): return self.index
 @currentLayout.setter
 def currentLayout(self,value): self.index=value;self.changed.emit()
app=QGuiApplication(sys.argv); view=QQuickView(); ctx=view.rootContext()
c=configparser.ConfigParser(); c.optionxform=str;c.read('theme.conf')
settings=dict(c['General']);settings['reducedMotion']='true' if '--reduced-motion' in sys.argv else 'false'
ctx.setContextProperty('config',settings)
k=Keyboard();ctx.setContextProperty('keyboard',k)
u=Model(['kanishk','guest']); sessions=Model(['Hyprland','Plasma']); sddm=Sddm()
ctx.setContextProperty('userModel',u);ctx.setContextProperty('sessionModel',sessions);ctx.setContextProperty('sddm',sddm)
view.setSource(QUrl.fromLocalFile(os.path.abspath('Main.qml')))
if view.status()==QQuickView.Error: sys.exit(1)
view.setResizeMode(QQuickView.SizeRootObjectToView);view.resize(1920,1080);view.show()
def check():
 root=view.rootObject(); view.grabWindow().save('/tmp/caelestia-new.png')
 indicator=root.findChild(QObject,'layoutIndicator');assert indicator.property('text')=='US'
 k.currentLayout=1;assert indicator.property('text')=='DE'
 if settings['reducedMotion']=='true':
  assert root.property('reveal')==1 and not root.property('backgroundDriftEnabled')
 # A slow authentication must block changes and duplicate submissions.
 original=sddm.called if hasattr(sddm,'called') else None
 root.setProperty('loading',True)
 QTest.keyClick(view,'x');QTest.keyClick(view,Qt.Key_Right);QTest.keyClick(view,Qt.Key_Return)
 assert root.property('buffer')=='' and getattr(sddm,'called',None)==original
 root.setProperty('loading',False)
 [QTest.keyClick(view,ch) for ch in 'test-password']; assert root.property('buffer')=='test-password'
 QTest.keyClick(view,Qt.Key_Return); assert sddm.called==('kanishk','test-password',0);assert root.property('loginFailed');assert not root.property('loading');assert root.property('buffer')==''
 QTest.keyClick(view,Qt.Key_Right);QTest.keyClick(view,Qt.Key_Up)
 [QTest.keyClick(view,ch) for ch in 'next'];QTest.keyClick(view,Qt.Key_Return);assert sddm.called==('guest','next',1)
 QTest.keyClick(view,Qt.Key_Tab);QTest.keyClick(view,Qt.Key_Tab)
 QTest.keyClick(view,Qt.Key_Return);assert not hasattr(sddm,'rebooted')
 QTest.keyClick(view,Qt.Key_Escape);QTest.keyClick(view,Qt.Key_Return);assert not hasattr(sddm,'rebooted')
 QTest.keyClick(view,Qt.Key_Return);assert sddm.rebooted
 QTest.keyClick(view,Qt.Key_Tab);QTest.keyClick(view,Qt.Key_Return);assert not hasattr(sddm,'poweredOff')
 QTest.keyClick(view,Qt.Key_Return);assert sddm.poweredOff
 view.resize(1366,768)
 QTimer.singleShot(500,finish)
def finish_impl():
 view.grabWindow().save('/tmp/caelestia-small.png')
 root=view.rootObject();sddm.loginSucceeded.emit();QTest.qWait(550)
 assert root.property('loginComplete') and root.findChild(QObject,'successFade').property('opacity')==1
 # Exercise low, charging, healthy, invalid and peripheral battery data.
 battery=QQuickView();battery.rootContext().setContextProperty('config',dict(c['General']))
 battery.setSource(QUrl.fromLocalFile(os.path.abspath('components/BatteryStatus.qml')))
 assert battery.status()!=QQuickView.Error
 with tempfile.TemporaryDirectory() as directory:
  path=Path(directory)/'BAT0';path.mkdir()
  def sample(capacity,status='Discharging',scope='System'):
   (path/'uevent').write_text(f'POWER_SUPPLY_TYPE=Battery\nPOWER_SUPPLY_SCOPE={scope}\nPOWER_SUPPLY_PRESENT=1\nPOWER_SUPPLY_CAPACITY={capacity}\nPOWER_SUPPLY_STATUS={status}\n')
  sample(15)
  battery.rootObject().setProperty('supplyDirectory',QUrl.fromLocalFile(directory));QTest.qWait(250)
  def descendants(item):
   for child in item.childItems():
    yield child
    yield from descendants(child)
  notice=next(x for x in descendants(battery.rootObject()) if x.objectName()=='batteryNotice')
  assert notice.property('low') and '15%' in notice.property('text')
  for capacity,status,scope,expected in [(10,'Charging','System',True),(80,'Discharging','System',False),('invalid','Discharging','System',False),(5,'Discharging','Device',False)]:
   sample(capacity,status,scope);notice.refresh();QTest.qWait(100);assert notice.property('low')==expected
   if status=='Charging':assert 'Charging' in notice.property('text')
 print('PASS: rendering, login/failure/success, input guard, layouts, sessions, power confirmation, battery states, reduced-motion configuration');app.quit()
def finish():
 try: finish_impl()
 except Exception:
  import traceback;traceback.print_exc();app.exit(1)
def guarded_check():
 try: check()
 except Exception:
  import traceback;traceback.print_exc();app.exit(1)
QTimer.singleShot(1800,guarded_check);sys.exit(app.exec())
