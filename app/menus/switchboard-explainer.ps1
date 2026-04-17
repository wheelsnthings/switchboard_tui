function New-SwitchboardExplainerMenuDefinition {
    $items = @(
        (New-MenuItem -Label 'Article View - Use Backspace To Return' -ItemType 'action' -Metadata @{ InfoText = 'This is a read-only article screen. Use Backspace or Left Arrow to return to the previous menu.' })
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'A switchboard was the central place where calls were connected.' -ItemType 'separator')
        (New-MenuItem -Label 'Before automatic dialing, an operator used cords and jacks' -ItemType 'separator')
        (New-MenuItem -Label 'to connect one line to another so two people could talk.' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'That idea maps well to this app.' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'Switchboard is a central routing surface for your work:' -ItemType 'separator')
        (New-MenuItem -Label '- it connects you to different project types' -ItemType 'separator')
        (New-MenuItem -Label '- it routes you into the right tools and settings' -ItemType 'separator')
        (New-MenuItem -Label '- it gives you one place to jump between projects,' -ItemType 'separator')
        (New-MenuItem -Label '  files, terminals, and AI workflows' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'So the name is not just about old phone hardware.' -ItemType 'separator')
        (New-MenuItem -Label 'It means this app is the control panel that connects' -ItemType 'separator')
        (New-MenuItem -Label 'the parts of your workflow.' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'Historical reference:' -ItemType 'separator')
        (New-MenuItem -Label 'https://en.wikipedia.org/wiki/Telephone_switchboard' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'Summary used here:' -ItemType 'separator')
        (New-MenuItem -Label '- a switchboard connected telephone circuits to establish calls' -ItemType 'separator')
        (New-MenuItem -Label '- operators manually made and broke those connections' -ItemType 'separator')
        (New-MenuItem -Label '- later systems automated much of that routing work' -ItemType 'separator')
    )

    return @{
        Title = 'What Is A Switchboard?'
        Items = $items
        MenuType = 'SwitchboardExplainerMenu'
    }
}
