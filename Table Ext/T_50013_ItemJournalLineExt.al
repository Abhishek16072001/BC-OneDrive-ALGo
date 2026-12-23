tableextension 50013 "Item Journal Line Ext" extends "Item Journal Line"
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
            DataClassification = ToBeClassified;
        }
        field(50002; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }


    }
}
