tableextension 50009 "Item Ledger Entry Ext" extends "Item Ledger Entry"
{
    fields
    {
        field(50000; "Manufacturing Date"; Date)
        {
            Caption = 'Manufacturing Date';
            DataClassification = ToBeClassified;
            Editable = false;

        }
        field(50001; "Reason Code"; Code[10])
        {
            DataClassification = ToBeClassified;
            Editable = false;

        }
        field(50002; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
            Editable = false;

        }
    }
}
