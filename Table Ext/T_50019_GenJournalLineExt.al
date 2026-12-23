tableextension 50019 "Gen. Journal Line Ext" extends "Gen. Journal Line"
{
    fields
    {
        field(50000; "MSME Type"; Option)
        {
            Caption = 'MSME Type';
            OptionMembers = " ",Micro,Small,Medium;
            DataClassification = ToBeClassified;
        }
        field(50001; "MSME No."; Code[30])
        {
            Caption = 'MSME No.';
            DataClassification = ToBeClassified;
        }
        field(50002; "Bill of Lading"; Text[100])
        {
            Caption = 'Bill of Lading';
            DataClassification = ToBeClassified;
        }
        field(50003; "Airway Bill No."; Code[50])
        {
            Caption = 'Airway Bill No.';
            DataClassification = ToBeClassified;
        }
        field(50004; "NSM Code"; Code[20]) { Caption = 'NSM Code'; DataClassification = ToBeClassified; }
        field(50005; "RSM Code"; Code[20]) { Caption = 'RSM Code'; DataClassification = ToBeClassified; }
        field(50006; "Zone Code"; Code[20])
        {
            Caption = 'Zone Code';
            DataClassification = ToBeClassified;
            TableRelation = "Zone Master"."Zone Code";

        }
        field(50007; "Region Code"; Code[20])
        {
            Caption = 'Region Code';
            DataClassification = ToBeClassified;
            TableRelation = if ("Zone Code" = filter(<> '')) "Region Master"."Region Code" where("Zone Code" = field("Zone Code"))
            else
            "Region Master"."Region Code";
        }
        field(50008; "Territory Code"; Code[20]) { Caption = 'Territory Code'; DataClassification = ToBeClassified; }
        field(50009; "Sales Order Types"; Option)
        {
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Order","India Blanket Order","India Capital Order","India Sample Order","India Invoice Only Order","India Progress Bill Order","India EEP Trial Out Order","India EPP Order";
            OptionCaption = ' ,India Order,India Blanket Order,India Capital Order,India Sample Order,India Invoice Only Order,India Progress Bill Order,India EEP Trial Out Order,India EPP Order';
        }
        field(50010; "Return Order Type"; Option)
        {
            Caption = 'Return Order Type';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Return/Credit Order","India Credit Only Order","India Return Only Order";
            OptionCaption = ' ,India Return/Credit Order,India Credit Only Order,India Return Only Order';
        }
        field(50011; "Customer Classification"; Option)
        {
            OptionMembers = " ",Employee,Government,Intercompany,Private;
            DataClassification = ToBeClassified;
        }
        field(50012; "Customer Type"; Option)
        {
            OptionMembers = " ",Customer,Dealer;
            DataClassification = ToBeClassified;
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


        field(50024; "Bill of Entry Value"; Decimal)
        {
            AutoFormatType = 2;
            AutoFormatExpression = Rec."Currency Code";
            Caption = 'Bill of Entry Value';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(50025; "Service Order Types"; Option)
        {
            Caption = 'Order Types';
            DataClassification = ToBeClassified;
            OptionMembers = " ","India Order","India Blanket Order","India Capital Order","India Sample Order","India Invoice Only Order","India Progress Bill Order","India EEP Trial Out Order","India EPP Order";
            OptionCaption = ' ,India Order,India Blanket Order,India Capital Order,India Sample Order,India Invoice Only Order,India Progress Bill Order,India EEP Trial Out Order,India EPP Order';
        }
        field(50026; Comment_; Text[750])
        {
            DataClassification = ToBeClassified;
        }
        field(50027; "Resource"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
    }
}
