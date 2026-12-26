function Get-FriendlyTypeName
{
    [CmdletBinding(DefaultParameterSetName = 'PowerShell')]
    [OutputType([string])]
    param
    (
        [Parameter(Mandatory, ValueFromPipeline, Position = 0)]
        [Type[]]$Type,

        [Parameter(ParameterSetName = 'CSharp')]
        [switch]$CSharpFormat,

        [Parameter(ParameterSetName = 'PowerShell')]
        [switch]$PowerShellFormat,

        [Parameter(ParameterSetName = 'Custom')]
        [switch]$CustomFormat,

        [switch]$Nested,

        [Parameter( ParameterSetName = 'Custom')]
        [ValidateNotNullOrEmpty()]
        [string]$Format = '{0}',

        [Parameter(Mandatory, ParameterSetName = 'Custom')]
        [string]$NullableFormat,

        [Parameter(Mandatory, ParameterSetName = 'Custom')]
        [string]$GenericFormat,

        [Parameter(Mandatory, ParameterSetName = 'Custom')]
        [string]$ArrayFormat
    )

    begin
    {
        switch ($PSCmdlet.ParameterSetName)
        {
            'CSharp'
            {
                $NullableFormat = 'Nullable<{0}>'
                $GenericFormat = '{0}<{1}>'
                $ArrayFormat = '{0}[]'
            }
            'PowerShell'
            {
                $NullableFormat = 'Nullable{0}'
                $GenericFormat = '{0}{1}'
                $ArrayFormat = '{0}[]'
            }
        }

        $PrimitiveTypes = @{
            [object]  = 'object'
            [bool]    = 'bool'
            [byte]    = 'byte'
            [char]    = 'char'
            [decimal] = 'decimal'
            [double]  = 'double'
            [float]   = 'float'
            [int]     = 'int'
            [long]    = 'long'
            [sbyte]   = 'sbyte'
            [string]  = 'string'
            [void]    = 'void'
        }
    }
    process
    {
        $Type.ForEach{
            $CurrentType = $_

            $Result = switch ($true)
            {
                $PrimitiveTypes.ContainsKey($CurrentType)
                {
                    $PrimitiveTypes[$CurrentType]
                    break
                }

                ($CurrentType.IsArray)
                {
                    $ArrayFormat -f (Get-FriendlyTypeName @PSBoundParameters -Type $CurrentType.GetElementType() -Nested)
                    break
                }

                (Test-NullableType -Type $CurrentType)
                {
                    $NullableFormat -f (Get-FriendlyTypeName @PSBoundParameters -Type $CurrentType.GetGenericArguments())
                    break
                }

                ($CurrentType.IsGenericType)
                {
                    $BaseName = $CurrentType.Name -replace '`.*$', ''
                    $Parameters = Get-FriendlyTypeName @PSBoundParameters -Type $CurrentType.GetGenericArguments()
                    ($GenericFormat -f $BaseName, $Parameters)
                    break
                }

                default
                {
                    $CurrentType.Name
                }
            }

            $EffectiveFormat = ($PowerShellFormat -and -not $Nested) ? '[{0}]' : $Format
            $EffectiveFormat -f $Result
        }
    }
}