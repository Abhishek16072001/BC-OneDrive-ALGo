tableextension 50043 "ResouceExt" extends Resource
{
    fields
    {
        field(50000; "Role Type"; Option)
        {
            OptionMembers = " ","Service Engineer",RSM,NSM;
            Caption = 'Role Type';
            DataClassification = ToBeClassified;



        }
        field(50001; "NSM Code"; Code[20])
        {
            Caption = 'NSM Code';
            DataClassification = ToBeClassified;
            TableRelation = "Resource"."No." where("Role Type" = const(NSM));

            trigger OnValidate()
            var
                NSMResource: Record "Resource";
            begin
                if (Rec."Role Type" = Rec."Role Type"::"Service Engineer") and ("NSM Code" <> '') then begin
                    if NSMResource.Get("NSM Code") then
                        "RSM Code" := NSMResource."RSM Code";
                end else if "NSM Code" = '' then
                        if "Role Type" = "Role Type"::"Service Engineer" then
                            "RSM Code" := '';
            end;
        }
        field(50002; "RSM Code"; Code[20])
        {
            Caption = 'RSM Code';
            DataClassification = ToBeClassified;
            TableRelation = "Resource"."No." where("Role Type" = const(RSM));
            trigger OnValidate()
            var
                SalePerson: Record "Resource";
            begin
                if SalePerson.Get(rec."RSM Code") then
                    rec."NSM Code" := SalePerson."NSM Code";
            end;
        }
        field(50003; "Employee ID"; Code[20])
        {
            Caption = 'Employee ID';
            DataClassification = ToBeClassified;
            TableRelation = Employee."No.";
        }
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
        field(50006; "Territory Code"; Code[20])
        {
            Caption = 'Territory Code';
            DataClassification = ToBeClassified;
            TableRelation = Territory.Code;
            trigger OnValidate()
            var
                Territory: Record Territory;
                "Region Master": Record "Region Master";
            begin
                REC."Region Code" := '';
                REC."Zone Code" := '';
                if Territory.Get("Territory Code") then begin
                    Rec.Validate("Region Code", Territory."Region Code");
                    if "Region Master".Get(Territory."Region Code") then
                        rec.Validate("Zone Code", "Region Master"."Zone Code");
                end;
                IF REC."Territory Code" = '' THEN begin
                    REC."Region Code" := '';
                    REC."Zone Code" := '';
                end;
            end;
        }
    }
}