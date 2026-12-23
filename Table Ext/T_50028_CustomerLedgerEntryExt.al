tableextension 50028 CustomerLedgerEntryExt extends "Cust. Ledger Entry"
{
    fields
    {
        field(50001; "NSM Code"; Code[20]) { Caption = 'NSM Code'; DataClassification = ToBeClassified; TableRelation = "Salesperson/Purchaser".Code; }
        field(50002; "RSM Code"; Code[20]) { Caption = 'RSM Code'; DataClassification = ToBeClassified; TableRelation = "Salesperson/Purchaser".Code; }
        field(50004; "Zone Code"; Code[20])
        {
            Caption = 'Zone Code';
            DataClassification = ToBeClassified;
            TableRelation = "Zone Master"."Zone Code";

        }
        field(50005; "Region Code"; Code[20])
        {
            Caption = 'Region Code';
            DataClassification = ToBeClassified;
            TableRelation = if ("Zone Code" = filter(<> '')) "Region Master"."Region Code" where("Zone Code" = field("Zone Code"))
            else
            "Region Master"."Region Code";
        }
        field(50006; "Territory Code"; Code[20]) { Caption = 'Territory Code'; DataClassification = ToBeClassified; }
        field(50007; "Sales Order Types"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Order","India Blanket Order","India Capital Order","India Sample Order","India Invoice Only Order","India Progress Bill Order","India EEP Trial Out Order","India EPP Order";
            OptionCaption = ' ,India Order,India Blanket Order,India Capital Order,India Sample Order,India Invoice Only Order,India Progress Bill Order,India EEP Trial Out Order,India EPP Order';
        }
        field(50008; "Return Order Type"; Option)
        {
            Caption = 'Return Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Return/Credit Order","India Credit Only Order","India Return Only Order";
            OptionCaption = ' ,India Return/Credit Order,India Credit Only Order,India Return Only Order';
        }
        field(50009; "Customer Classification"; Option)
        {
            OptionMembers = " ",Employee,Government,Intercompany,Private;
            DataClassification = ToBeClassified;
        }
        field(50010; "Customer Type"; Option)
        {
            OptionMembers = " ",Customer,Dealer;
            DataClassification = ToBeClassified;
        }
        field(50011; "Service Order Types"; Option)
        {
            Caption = 'Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Service Charges Order","India Service Parts Order";
        }
        field(50012; "Resource"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
    }
}
