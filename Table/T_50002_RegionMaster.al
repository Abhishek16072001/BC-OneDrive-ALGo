table 50002 "Region Master"
{
    Caption = 'Region Master';
    DataClassification = ToBeClassified;
    LookupPageId = "Region Master List";
    DrillDownPageId = "Region Master List";

    fields
    {
        field(50000; "Region Code"; Code[20])
        {
            Caption = 'Region Code';
            DataClassification = ToBeClassified;
            NotBlank = true;
        }
        field(50001; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = ToBeClassified;
        }
        field(50002; "Zone Code"; Code[20])
        {
            Caption = 'Zone Code';
            DataClassification = ToBeClassified;
            TableRelation = "Zone Master"."Zone Code";
        }
    }

    keys
    {
        key(PK; "Region Code")
        {
            Clustered = true;
        }
    }
}

