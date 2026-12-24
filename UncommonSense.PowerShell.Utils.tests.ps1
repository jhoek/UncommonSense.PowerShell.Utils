Describe UncommonSense.PowerShell.Utils {
    Context 'Get-FriendlyTypeName' {
        It 'Returns the correct C# type name' {
            Get-FriendlyTypeName -Type $Type -CSharpFormat | Should -Be $Expected
        } -ForEach @(
            @{Type = ([System.Int32]); Expected = 'int' }
            @{Type = ([System.String]); Expected = 'string' }
            @{Type = ([Nullable[System.Int32]]); Expected = 'Nullable<int>' }
            @{Type = ([IEnumerable[System.Int32]]); Expected = 'IEnumerable<int>' }
        )

        It 'Returns the correct PowerShell type name' {
            Get-FriendlyTypeName -Type $Type -PowerShellFormat | Should -Be $Expected
        } -ForEach @(
            @{Type = ([System.Int32]); Expected = '[int]' }
        )
    }
}