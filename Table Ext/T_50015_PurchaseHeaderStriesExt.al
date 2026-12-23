tableextension 50015 "Purchase Header StriesExt" extends "Purchase Header"
{
    fields
    {
        field(50000; "MSME Type"; Option)
        {
            Caption = 'MSME Type';
            OptionMembers = " ",Micro,Small,Medium;
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50001; "MSME No."; Code[30])
        {
            Caption = 'MSME No.';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50015; "Terms & Conditions"; Text[250])
        {
            Caption = 'Terms & Conditions';
            DataClassification = ToBeClassified;
            TableRelation = "Terms & Conditions Master".Code;
        }
        field(50016; "Bill of Lading"; Text[100])
        {
            Caption = 'Bill of Lading';
            DataClassification = ToBeClassified;
        }
        field(50017; "Airway Bill No."; Code[50])
        {
            Caption = 'Airway Bill No.';
            DataClassification = ToBeClassified;
        }
        field(50018; "Service Order No."; Code[20])
        {
            DataClassification = ToBeClassified;
            // TableRelation = "Service Header"."No."; //becasue requriment ye hai ki manual bhi daal sakte
            trigger OnLookup()
            var
                "Service Header": Record "Service Header";
            begin
                if Page.RunModal(0, "Service Header") = Action::LookupOK then
                    rec.Validate("Service Order No.", "Service Header"."No.");
            end;
        }
        field(50019; "PO Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ",Direct,Indirect,Capex;
        }
        field(50020; "Bill of Entry Reference No."; Text[50])
        {
            DataClassification = ToBeClassified;
        }
    }
}
