pageextension 50039 ServiceQuotesCardExt extends "Service Quote"
{
    layout
    {
        addafter("Salesperson Code")
        {
            field("NSM Code"; Rec."NSM Code")
            {
                ApplicationArea = all;
            }
            field("RSM Code"; Rec."RSM Code")
            {
                ApplicationArea = all;
            }
            field("Zone Code"; Rec."Zone Code")
            {
                ApplicationArea = all;
            }
            field("Region Code"; Rec."Region Code")
            {
                ApplicationArea = all;
            }
            field("Territory Code"; Rec."Territory Code")
            {
                ApplicationArea = all;
            }
            field("Service Order Types"; Rec."Service Order Types")
            {
                ApplicationArea = all;
                Caption = 'Order Type';
            }
            field("Customer Classification"; Rec."Customer Classification")
            {
                ApplicationArea = all;
            }
            field("Customer Type"; Rec."Customer Type")
            {
                ApplicationArea = all;
            }
        }
    }
    actions
    {
        addafter(AttachAsPDF)
        {
            action("Service Qutoe Form")
            {
                ApplicationArea = all;
                PromotedCategory = Report;
                Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    ServiceHeader: Record "Service Header";
                begin

                    ServiceHeader.SetRange("No.", Rec."No.");
                    if ServiceHeader.FindFirst() then begin
                        Report.Run(Report::"Service Quote Report", true, true, ServiceHeader);
                    end;
                end;
            }
        }
    }
}
