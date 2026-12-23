table 50000 "Terms & Conditions Master"
{
    Caption = 'Terms & Conditions Master';
    DataClassification = ToBeClassified;
    LookupPageId = "Terms & Conditions";
    DrillDownPageId = "Terms & Conditions";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
        }
        field(2; Description; Text[250])
        {
            Caption = 'Description';
        }
        field(3; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
    }
    keys
    {
        key(PK; "Code", "Line No.")
        {
            Clustered = true;
        }
    }
    fieldgroups
    {
        fieldgroup(DropDown; Code)
        {
        }
    }
}
