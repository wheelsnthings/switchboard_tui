function New-MachineRetrofitHowToMenuDefinition {
    param(
        [Parameter(Mandatory)]
        [string]$ProjectPath
    )

    $items = @(
        (New-MenuItem -Label 'How To Use This Module - Use Backspace To Return' -ItemType 'action' -Metadata @{ InfoText = 'This is a read-only guide for the Machine Retrofit workflow. Use Backspace or Left Arrow to return to the project menu.' })
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'Use this project like a structured lab notebook for reverse engineering.' -ItemType 'separator')
        (New-MenuItem -Label 'The basic order of operations is:' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label '1. Put new material in inbox/' -ItemType 'separator')
        (New-MenuItem -Label '   Example: manuals, photos, captures, dumps, notes, code files.' -ItemType 'separator')
        (New-MenuItem -Label '2. Use Register Source' -ItemType 'separator')
        (New-MenuItem -Label '   This officially brings the source into data/raw/ and adds it to data/sources.json.' -ItemType 'separator')
        (New-MenuItem -Label '3. If the source is large, use Chunk Large Source' -ItemType 'separator')
        (New-MenuItem -Label '   This makes a chunk workspace for something too big to work with as one piece.' -ItemType 'separator')
        (New-MenuItem -Label '4. Use Create Extraction Batch when you want a structured source pass' -ItemType 'separator')
        (New-MenuItem -Label '   This is useful when one or more sources need organized extraction work.' -ItemType 'separator')
        (New-MenuItem -Label '5. Run AI or do extraction work' -ItemType 'separator')
        (New-MenuItem -Label '   Save in-progress work in data/extracted/ or a chunk workspace.' -ItemType 'separator')
        (New-MenuItem -Label '6. Use Curate Extracted Data only when output is worth keeping' -ItemType 'separator')
        (New-MenuItem -Label '   This promotes cleaner results into data/curated/.' -ItemType 'separator')
        (New-MenuItem -Label '7. Use Record Experiment after real testing' -ItemType 'separator')
        (New-MenuItem -Label '   This is for what you actually tried on the machine, board, controller, or software.' -ItemType 'separator')
        (New-MenuItem -Label '8. Use Create Finding when you trust a conclusion' -ItemType 'separator')
        (New-MenuItem -Label '   Findings are stronger than notes and should be backed by evidence.' -ItemType 'separator')
        (New-MenuItem -Label '9. Use Create Hypothesis when something might be true but is not proven' -ItemType 'separator')
        (New-MenuItem -Label '   Hypotheses are for open models, contradictions, and next-test ideas.' -ItemType 'separator')
        (New-MenuItem -Label '10. Use Build Reverse Engineering Context before asking a focused AI question' -ItemType 'separator')
        (New-MenuItem -Label '    This gathers relevant sources, findings, hypotheses, and experiments.' -ItemType 'separator')
        (New-MenuItem -Label ' ' -ItemType 'separator')
        (New-MenuItem -Label 'Simple mental model:' -ItemType 'separator')
        (New-MenuItem -Label '- raw = original material' -ItemType 'separator')
        (New-MenuItem -Label '- extracted = working notes and intermediate output' -ItemType 'separator')
        (New-MenuItem -Label '- curated = cleaned technical knowledge' -ItemType 'separator')
        (New-MenuItem -Label '- experiments = what you tested' -ItemType 'separator')
        (New-MenuItem -Label '- findings = what you believe is true enough to rely on' -ItemType 'separator')
        (New-MenuItem -Label '- hypotheses = ideas that still need proof' -ItemType 'separator')
    )

    return @{
        Title = 'How To Use Machine Retrofit'
        Items = $items
        MenuType = 'MachineRetrofitHowToMenu'
        MenuKey = ("machine-retrofit-how-to|{0}" -f $ProjectPath.ToLowerInvariant())
        Path = $ProjectPath
    }
}
