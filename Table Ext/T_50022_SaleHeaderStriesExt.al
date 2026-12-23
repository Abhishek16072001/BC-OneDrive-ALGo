tableextension 50022 "Sale Header StriesExt" extends "Sales Header"
{

    fields
    {
        modify("Salesperson Code")
        {

            trigger OnAfterValidate()
            var
                Salesperson: Record "Salesperson/Purchaser";
            begin
                if Salesperson.Get(rec."Salesperson Code") then begin
                    rec."NSM Code" := Salesperson."NSM Code";
                    rec."RSM Code" := Salesperson."RSM Code";
                    rec."Zone Code" := Salesperson."Zone Code";
                    rec."Region Code" := Salesperson."Region Code";
                    rec."Territory Code" := Salesperson."Territory Code";
                    // rec.Modify();
                end else begin
                    rec."NSM Code" := '';
                    rec."RSM Code" := '';
                    rec."Zone Code" := '';
                    rec."Region Code" := '';
                    rec."Territory Code" := '';
                    rec.Modify();
                end;
            end;

        }
        field(50001; "NSM Code"; Code[20])
        {
            Caption = 'NSM Code';
            DataClassification = ToBeClassified;
            TableRelation = "Salesperson/Purchaser".Code;
            Editable = false;
        }
        field(50002; "RSM Code"; Code[20])
        {
            Caption = 'RSM Code';
            DataClassification = ToBeClassified;
            TableRelation = "Salesperson/Purchaser".Code;
            Editable = false;

        }
        field(50004; "Zone Code"; Code[20])
        {
            Caption = 'Zone Code';
            DataClassification = ToBeClassified;
            TableRelation = "Zone Master"."Zone Code";
            Editable = false;


        }
        field(50005; "Region Code"; Code[20])
        {
            Caption = 'Region Code';
            DataClassification = ToBeClassified;
            Editable = false;
            TableRelation = if ("Zone Code" = filter(<> '')) "Region Master"."Region Code" where("Zone Code" = field("Zone Code"))
            else
            "Region Master"."Region Code";
        }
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
