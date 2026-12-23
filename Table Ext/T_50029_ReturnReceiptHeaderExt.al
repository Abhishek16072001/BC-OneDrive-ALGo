tableextension 50029 ReturnReceiptHeaderExt extends "Return Receipt Header"
{
    fields
    {
        field(50001; "NSM Code"; Code[20]) { Caption = 'NSM Code'; DataClassification = ToBeClassified; }
        field(50002; "RSM Code"; Code[20]) { Caption = 'RSM Code'; DataClassification = ToBeClassified; }
        field(50004; "Zone Code"; Code[20]) { Caption = 'Zone Code'; DataClassification = ToBeClassified; }
        field(50005; "Region Code"; Code[20]) { Caption = 'Region Code'; DataClassification = ToBeClassified; }
        field(50006; "Territory Code"; Code[20]) { Caption = 'Territory Code'; DataClassification = ToBeClassified; }
        field(50008; "Return Order Type"; Option)
        {
            Caption = 'Return Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Return/Credit Order","India Credit Only Order","India Return Only Order";
            OptionCaption = ' ,India Return/Credit Order,India Credit Only Order,India Return Only Order';
        }
    }
}
