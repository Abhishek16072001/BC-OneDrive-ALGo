pageextension 50035 PostedServiceinvCardExt extends "Posted Service Invoice"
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
            field("Service Order Type"; Rec."Service Order Type")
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
        addafter("&Invoice")
        {
            group(Form)
            {

                action("Service Tax Invoice Form")
                {
                    ApplicationArea = all;
                    Image = Print;
                    // PromotedCategory = Report;
                    // Promoted = true;
                    trigger OnAction()
                    var
                        SaleInvHdr: Record "Service Invoice Header";
                    begin
                        SaleInvHdr.Reset();
                        SaleInvHdr.SetRange("No.", rec."No.");
                        if SaleInvHdr.FindFirst() then
                            Report.RunModal(Report::"Service Tax Invoice", true, true, SaleInvHdr);
                    end;
                }
            }
        }
        addafter(Category_Category4)
        {
            group(Forms)
            {
                actionref(ServiceTaxInvoiceForm_Promoted; "Service Tax Invoice Form")
                {

                }
            }

        }

    }
}
