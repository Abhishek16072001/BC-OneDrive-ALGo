pageextension 50040 ServiceQuotsSubfromExt extends "Service Quote Subform"
{
    layout
    {
        addafter(Description)
        {
            field("Regulatory Check"; Rec."Regulatory Check")
            {
                ApplicationArea = all;
            }
            field("Parent Item"; Rec."Parent Item")
            {
                ApplicationArea = all;
            }
            field("Parent Item Code"; Rec."Parent Item Code")
            {
                ApplicationArea = all;
            }
        }
    }
    actions
    {
        addafter(Dimensions)
        {
            action("Update Regulatory Check")
            {
                ApplicationArea = all;
                Image = UpdateDescription;

                trigger OnAction()
                var
                    Item: Record Item;
                    ServiceItemLine: Record "Service Item Line";
                begin
                    ServiceItemLine.Reset();
                    ServiceItemLine.SetRange("Document No.", rec."Document No.");
                    if ServiceItemLine.FindSet() then begin
                        repeat
                            if item.Get(ServiceItemLine."Item No.") then ServiceItemLine."Regulatory Check" := item."Regulatory Check";
                            ServiceItemLine.Modify();
                        until ServiceItemLine.Next() = 0;
                    end;
                end;
            }
        }
    }
    var
        OpportunityList: Page "Opportunity List";
}


