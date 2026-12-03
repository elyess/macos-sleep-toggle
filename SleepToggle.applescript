use AppleScript version "2.4"
use framework "Foundation"
use framework "AppKit"
use scripting additions

property statusItem : missing value
property disableMenuItem : missing value
property enableMenuItem : missing value

on run
	my performSelectorOnMainThread:"setupMenuBar" withObject:(missing value) waitUntilDone:true
end run

on setupMenuBar()
	set bar to current application's NSStatusBar's systemStatusBar()
	set statusItem to bar's statusItemWithLength:(current application's NSVariableStatusItemLength)
	
	set statusMenu to current application's NSMenu's alloc()'s init()
	
	set disableMenuItem to (current application's NSMenuItem's alloc()'s initWithTitle:"Disable Sleep (Stay Awake)" action:"disableSleep:" keyEquivalent:"")
	disableMenuItem's setTarget:me
	statusMenu's addItem:disableMenuItem
	
	set enableMenuItem to (current application's NSMenuItem's alloc()'s initWithTitle:"Enable Sleep (Normal)" action:"enableSleep:" keyEquivalent:"")
	enableMenuItem's setTarget:me
	statusMenu's addItem:enableMenuItem
	
	statusMenu's addItem:(current application's NSMenuItem's separatorItem())
	
	set quitItem to (current application's NSMenuItem's alloc()'s initWithTitle:"Quit" action:"terminateApp:" keyEquivalent:"q")
	quitItem's setTarget:me
	statusMenu's addItem:quitItem
	
	statusItem's setMenu:statusMenu
	
	set isDisabled to my checkSleepDisabled()
	my updateUI(isDisabled)
end setupMenuBar

on setSleepDisabled(shouldDisable)
	if shouldDisable then
		set stateFlag to "1"
	else
		set stateFlag to "0"
	end if
	
	set authBinary to "/Applications/SleepToggle.app/Contents/Resources/auth"
	do shell script quoted form of authBinary & " && /usr/bin/sudo -n /usr/bin/pmset -a disablesleep " & stateFlag
end setSleepDisabled

on disableSleep:sender
	try
		my setSleepDisabled(true)
		my updateUI(true)
	on error errMsg number errNum
		if errNum is not 1 and errNum is not -128 then
			display alert "Failed to Disable Sleep" message errMsg
		end if
	end try
end disableSleep:

on enableSleep:sender
	try
		my setSleepDisabled(false)
		my updateUI(false)
	on error errMsg number errNum
		if errNum is not 1 and errNum is not -128 then
			display alert "Failed to Enable Sleep" message errMsg
		end if
	end try
end enableSleep:

on checkSleepDisabled()
	try
		set statusText to do shell script "/usr/bin/pmset -g | grep -i SleepDisabled"
		return (statusText contains "1")
	on error
		return false
	end try
end checkSleepDisabled

on updateUI(sleepIsDisabled)
	if sleepIsDisabled then
		set symbolName to "bolt.fill"
		disableMenuItem's setState:1
		enableMenuItem's setState:0
	else
		set symbolName to "moon.zzz.fill"
		disableMenuItem's setState:0
		enableMenuItem's setState:1
	end if
	
	set img to current application's NSImage's imageWithSystemSymbolName:symbolName accessibilityDescription:"Sleep Toggle"
	if img is not missing value then
		img's setTemplate:true
		statusItem's button()'s setImage:img
	else if sleepIsDisabled then
		statusItem's button()'s setTitle:"⚡"
	else
		statusItem's button()'s setTitle:"💤"
	end if
end updateUI

on terminateApp:sender
	current application's NSApp's terminate:me
end terminateApp:
