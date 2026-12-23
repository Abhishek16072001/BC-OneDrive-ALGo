table 50001 "Zone Master"
{
    Caption = 'Zone Master';
    DataClassification = ToBeClassified;
    LookupPageId = "Zone Master List";
    DrillDownPageId = "Zone Master List";

    fields
    {
        field(50000; "Zone Code"; Code[20])
        {
            Caption = 'Zone Code';
            DataClassification = ToBeClassified;
            NotBlank = true;
        }
        field(50001; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(PK; "Zone Code")
        {
            Clustered = true;
        }
    }
}

