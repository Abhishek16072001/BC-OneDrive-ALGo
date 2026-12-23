tableextension 50018 "Vendor Ledger Entry Ext" extends "Vendor Ledger Entry"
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
            DataClassification = CustomerContent;
            Editable = false;

        }
        field(50016; "Bill of Lading"; Text[100])
        {
            Caption = 'Bill of Lading';
            DataClassification = CustomerContent;
            Editable = false;

        }
        field(50017; "Airway Bill No."; Code[50])
        {
            Caption = 'Airway Bill No.';
            DataClassification = CustomerContent;
            Editable = false;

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
        field(50021; "Bill of Entry No."; text[20])
        {
            Caption = 'Bill of Entry No.';
            DataClassification = CustomerContent;
        }
        field(50022; "Bill of Entry Date"; date)
        {
            caption = 'Bill of Entry Date';
            DataClassification = CustomerContent;
        }
        field(50024; "Bill of Entry Value"; Decimal)
        {
            AutoFormatType = 2;
            AutoFormatExpression = Rec."Currency Code";
            Caption = 'Bill of Entry Value';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(50025; Comment; Text[750])
        {
            DataClassification = ToBeClassified;
        }
    }

    var
        P: Record "Purchase Header";
}
