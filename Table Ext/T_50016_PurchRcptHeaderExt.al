tableextension 50016 "Purch. Rcpt. Header Ext" extends "Purch. Rcpt. Header"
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
        field(50018; "Service Order No."; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Service Header"."No.";
            Editable = false;

        }
        field(50019; "PO Type"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ",Direct,Indirect,Capex;
            Editable = false;

        }
        field(50020; "Bill of Entry Reference No."; Text[50])
        {
            DataClassification = ToBeClassified;
            Editable = false;

        }
    }
}
