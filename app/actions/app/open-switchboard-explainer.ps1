function Invoke-AppOpenSwitchboardExplainer {
    param(
        [hashtable]$Context = @{}
    )

    $message = @'
What Is A Switchboard?

A telephone switchboard was the central place where calls were connected.
Before automatic dialing took over, a human operator used cords and jacks
to connect one line to another so two people could talk.

That idea maps well to this app.

Switchboard is a central routing surface for your work:
- it connects you to different project types
- it routes you into the right tools and settings
- it gives you one place to jump between projects, files, terminals, and AI workflows

So the name is not about old phone hardware for its own sake.
It means this app is the control panel that connects the parts of your workflow.

Historical reference:
https://en.wikipedia.org/wiki/Telephone_switchboard

Summary used here:
- a switchboard connected telephone circuits to establish calls
- operators manually made and broke those connections
- later systems automated much of that routing work

In the same way, this Switchboard helps you make connections between
modules, projects, directories, tools, and work modes from one place.
'@

    Show-Message -Message $message
}
