tableextension 50004 "Sale Line Archive Ext" extends "Sales Line Archive"
{
    fields
    {
        field(50000; "Regulatory Check"; Boolean)
        {
            Caption = 'Regulatory Check';
            DataClassification = ToBeClassified;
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
        }
        field(50011; "Parent Item Code"; Code[20])
        {
            Caption = 'Parent Item Code';
            DataClassification = ToBeClassified;
        }
        field(50012; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
    }
}
