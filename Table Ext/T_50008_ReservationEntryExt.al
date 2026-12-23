tableextension 50008 "Reservation Entry Ext" extends "Reservation Entry"
{
    fields
    {
        field(50000; "Manufacturing Date"; Date)
        {
            Caption = 'Manufacturing Date';
            DataClassification = ToBeClassified;
        }
        field(50001; "New Manufacturing Date"; Date)
        {
            Caption = 'New Manufacturing Date';
            DataClassification = ToBeClassified;
        }
    }
}
