tableextension 50038 "Service Item Line Ext" extends "Service Item Line"
{
    fields
    {
        field(50000; "Regulatory Check"; Boolean)
        {
            Caption = 'Regulatory Check';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(50001; "NSM Code"; Code[20]) { Caption = 'NSM Code'; DataClassification = ToBeClassified; }
        field(50002; "RSM Code"; Code[20]) { Caption = 'RSM Code'; DataClassification = ToBeClassified; }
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
        field(50010; "Parent Item"; Boolean)
        {
            Caption = 'Parent Item';
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                if Rec."Parent Item" then
                    Rec."Parent Item Code" := '';
            end;
        }
        field(50011; "Parent Item Code"; Code[20])
        {
            Caption = 'Parent Item Code';
            DataClassification = ToBeClassified;

            trigger OnLookup()
            var
                ParentSalesLine: Record "Sales Line";
            begin
                ParentSalesLine.SetRange("Document Type", Rec."Document Type");
                ParentSalesLine.SetRange("Document No.", Rec."Document No.");
                ParentSalesLine.SetRange("Parent Item", true);
                ParentSalesLine.SetFilter("Line No.", '<>%1', Rec."Line No.");
                if Page.RunModal(0, ParentSalesLine) = Action::LookupOK then
                    rec.Validate("Parent Item Code", ParentSalesLine."No.");
            end;

            trigger OnValidate()
            var
                ParentSalesLine: Record "Sales Line";
            begin
                if rec."Parent Item Code" = '' then
                    exit;
                if Rec."Parent Item" then
                    Error('A Parent Item cannot be linked to another Parent Item.');

                ParentSalesLine.SetRange("Document Type", Rec."Document Type");
                ParentSalesLine.SetRange("Document No.", Rec."Document No.");
                ParentSalesLine.SetRange("Parent Item", true);
                ParentSalesLine.SetRange("No.", Rec."Parent Item Code");
                ParentSalesLine.SetFilter("Line No.", '<>%1', Rec."Line No.");
                if ParentSalesLine.IsEmpty() then
                    Error('Parent Item Code %1 must be marked as a Parent Item on a different line in this document.', "Parent Item Code");
            end;
        }
        field(50012; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }

    }
}
