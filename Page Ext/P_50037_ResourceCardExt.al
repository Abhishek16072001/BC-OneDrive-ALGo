pageextension 50037 ResourceCardExt extends "Resource Card"
{
    layout
    {
        addlast(General)
        {

            field("Role Type"; Rec."Role Type")
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                    UpdateFieldEditability();
                end;
            }
            field("RSM Code"; Rec."RSM Code")
            {
                ApplicationArea = All;
                Editable = RSMCodeEditable;
            }
            field("NSM Code"; Rec."NSM Code")
            {
                ApplicationArea = All;
                Editable = NSMCodeEditable;
            }

            field("Employee ID"; Rec."Employee ID")
            {
                ApplicationArea = All;
            }
            field("Territory Code"; Rec."Territory Code")
            {
                ApplicationArea = All;
            }
            field("Region Code"; Rec."Region Code")
            {
                ApplicationArea = All;
                Editable = SalespersonOnly;
            }
            field("Zone Code"; Rec."Zone Code")
            {
                ApplicationArea = All;
                Editable = SalespersonOnly;
            }

        }
    }


    trigger OnAfterGetCurrRecord()
    begin
        UpdateFieldEditability();
    end;

    local procedure UpdateFieldEditability()
    begin
        SalespersonOnly := Rec."Role Type" = Rec."Role Type"::"Service Engineer";
        NSMCodeEditable := Rec."Role Type" in [Rec."Role Type"::RSM, Rec."Role Type"::"Service Engineer"];
        RSMCodeEditable := Rec."Role Type" in [Rec."Role Type"::NSM, Rec."Role Type"::"Service Engineer"];
        // RSMCodeEditable := Rec."Role Type" = Rec."Role Type"::NSM;
    end;

    var
        NSMCodeEditable: Boolean;
        RSMCodeEditable: Boolean;
        SalespersonOnly: Boolean;
}
