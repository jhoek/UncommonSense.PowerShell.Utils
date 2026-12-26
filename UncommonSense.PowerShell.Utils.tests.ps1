Describe UncommonSense.PowerShell.Utils {
    Context 'Get-FriendlyTypeName' {
        It 'Returns the correct C# type name' {
            Get-FriendlyTypeName -Type $Type -CSharpFormat | Should -Be $Expected
        } -ForEach @(
            @{Type = ([System.Int32]); Expected = 'int' }
            @{Type = ([System.String]); Expected = 'string' }
            @{Type = ([System.Nullable[System.Int32]]); Expected = 'Nullable<int>' }
            @{Type = ([System.Collections.Generic.IEnumerable[System.Int32]]); Expected = 'IEnumerable<int>' }
            @{Type = ([System.String[]]); Expected = 'string[]' }
        )

        It 'Returns the correct PowerShell type name' {
            Get-FriendlyTypeName -Type $Type -PowerShellFormat | Should -Be $Expected
        } -ForEach @(
            @{Type = ([System.Int32]); Expected = '[int]' }
            @{Type = ([System.String]); Expected = '[string]' }
            @{Type = ([System.Nullable[System.Int32]]); Expected = '[Nullable[int]]' }
            @{Type = ([System.Collections.Generic.IEnumerable[System.Int32]]); Expected = '[IEnumerable[int]]' }
            @{Type = ([System.String[]]); Expected = '[string[]]' }
        )

        It 'Returns the correct custom type name' {
            Get-FriendlyTypeName -Type $Type -CustomFormat -Format 'Z{0}Z' -NullableFormat 'A{0}A' -GenericFormat 'B{0}B' -ArrayFormat 'C{0}C' | Should -Be $Expected
        } -ForEach @(
            @{Type = ([System.Int32]); Expected = 'ZintZ' }
            @{Type = ([System.String]); Expected = 'ZstringZ' }
            @{Type = ([System.Nullable[System.Int32]]); Expected = 'ZAZintZAZ' }
            @{Type = ([System.Collections.Generic.IEnumerable[System.Int32]]); Expected = 'ZBIEnumerableBZ' }
            @{Type = ([System.String[]]); Expected = '[string[]]' }
        )
    }
}