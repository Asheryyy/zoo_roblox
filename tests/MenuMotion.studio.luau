-- Run on the Studio client during Play.
local player = game.Players.LocalPlayer
local skin = require(player.PlayerScripts.Client.ZooSkin)
local screen = Instance.new("ScreenGui")
screen.Enabled = false
screen.Parent = player.PlayerGui
local ui = skin.mount(screen)
task.wait()
local home = ui.panel.Position
ui.setOpen(false)
task.wait(.05)
ui.setOpen(true)
task.wait(.35)
assert(ui.panel.Visible and ui.panel.Interactable and ui.panel.Position == home)
ui.setOpen(false)
task.wait(.3)
assert(not ui.panel.Visible)
ui.notify("First")
task.wait(.5)
ui.notify("Second", true)
task.wait(3.8)
assert(ui.root.Toast.Visible and ui.root.Toast.Text:find("Second") and not ui.goal.Visible)
task.wait(.6)
assert(not ui.root.Toast.Visible and ui.goal.Visible)
screen:Destroy()
return "OK"
