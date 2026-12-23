tableextension 50000 "Item_Ext" extends Item
{
    fields
    {
        field(50000; "Regulatory Check"; Boolean)
        {
            Caption = 'Regulatory Check';
            DataClassification = ToBeClassified;
        }
        field(50001; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(50002; "Shortcut Dimension 5 Code"; text[50])
        {
            CaptionClass = '1,2,5';
            Caption = 'Shortcut Dimension 5 Code';
            ToolTip = 'Specifies the code for Shortcut Dimension 5, which is one of dimension codes that you set up in the General Ledger Setup window.';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("Default Dimension"."Dimension Value Code" where("Table ID" = filter(27), "No." = field("No.")));

        }

    }
}
