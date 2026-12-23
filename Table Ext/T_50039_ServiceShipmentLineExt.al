tableextension 50039 "Service Shipment Line Ext" extends "Service Shipment Line"
{
    fields
    {
        field(50000; "Regulatory Check"; Boolean)
        {
            Caption = 'Regulatory Check';
            DataClassification = ToBeClassified;
            Editable = false;

        }
        field(50001; "NSM Code"; Code[20]) { Caption = 'NSM Code'; DataClassification = ToBeClassified; Editable = false; }
        field(50002; "RSM Code"; Code[20]) { Caption = 'RSM Code'; DataClassification = ToBeClassified; Editable = false; }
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
            TableRelation = if ("Zone Code" = filter(<> '')) "Region Master"."Region Code" where("Zone Code" = field("Zone Code"))
            else
            "Region Master"."Region Code";
            Editable = false;

        }
        field(50006; "Territory Code"; Code[20]) { Caption = 'Territory Code'; DataClassification = ToBeClassified; Editable = false; }
        field(50010; "Parent Item"; Boolean)
        {
            Caption = 'Parent Item';
            DataClassification = ToBeClassified;
            Editable = false;

        }
        field(50011; "Parent Item Code"; Code[20])
        {
            Caption = 'Parent Item Code';
            DataClassification = ToBeClassified;
            Editable = false;

        }
        field(50012; "Product Business Line"; Text[100])
        {
            DataClassification = ToBeClassified;
            Editable = false;

        }

    }
}
