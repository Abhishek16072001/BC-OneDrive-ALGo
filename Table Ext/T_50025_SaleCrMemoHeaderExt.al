tableextension 50025 SaleCrMemoHeaderExt extends "Sales Cr.Memo Header"
{
    fields
    {
        field(50001; "NSM Code"; Code[20]) { Caption = 'NSM Code'; DataClassification = ToBeClassified; Editable = false; }
        field(50002; "RSM Code"; Code[20]) { Caption = 'RSM Code'; DataClassification = ToBeClassified; Editable = false; }
        field(50004; "Zone Code"; Code[20]) { Caption = 'Zone Code'; DataClassification = ToBeClassified; Editable = false; }
        field(50005; "Region Code"; Code[20]) { Caption = 'Region Code'; DataClassification = ToBeClassified; Editable = false; }
        field(50006; "Territory Code"; Code[20])
        {
            Caption = 'Territory Code';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50007; "Sales Order Types"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Order","India Blanket Order","India Capital Order","India Sample Order","India Invoice Only Order","India Progress Bill Order","India EEP Trial Out Order","India EPP Order";
            OptionCaption = ' ,India Order,India Blanket Order,India Capital Order,India Sample Order,India Invoice Only Order,India Progress Bill Order,India EEP Trial Out Order,India EPP Order';
            Editable = false;
        }
        field(50008; "Return Order Type"; Option)
        {
            Caption = 'Return Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Return/Credit Order","India Credit Only Order","India Return Only Order";
            OptionCaption = ' ,India Return/Credit Order,India Credit Only Order,India Return Only Order';
            Editable = false;
        }
        field(50009; "Customer Classification"; Option)
        {
            OptionMembers = " ",Employee,Government,Intercompany,Private;
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50010; "Customer Type"; Option)
        {
            OptionMembers = " ",Customer,Dealer;
            DataClassification = ToBeClassified;
            Editable = false;
        }
    }
}
