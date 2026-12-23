pageextension 50013 PostedSaleinvCardExt extends "Posted Sales Invoice"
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
            field("Sales Order Types"; Rec."Sales Order Types")
            {
                ApplicationArea = all;
            }
            field("Customer Classification"; Rec."Customer Classification")
            {
                ApplicationArea = all;
            }
        }
    }
    actions
    {
        addafter(IncomingDocument)
        {
            action("Tax Invoice Form")
            {
                ApplicationArea = all;
                Image = Print;
                // PromotedCategory = Report;
                // Promoted = true;
                trigger OnAction()
                var
                    SaleInvHdr: Record "Sales Invoice Header";
                begin
                    SaleInvHdr.Reset();
                    SaleInvHdr.SetRange("No.", rec."No.");
                    if SaleInvHdr.FindFirst() then
                        Report.RunModal(Report::"Tax Invoice", true, true, SaleInvHdr);
                end;
            }
        }
        addafter("Category_Incoming Document")
        {
            group(Forms)
            {
                actionref(TaxInvoiceForm_Promoted; "Tax Invoice Form")
                {

                }
            }
        }
    }
}
