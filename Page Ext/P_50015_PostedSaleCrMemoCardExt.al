pageextension 50015 PostedSaleCrMemoCardExt extends "Posted Sales Credit Memo"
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
            field("Return Order Type"; Rec."Return Order Type")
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
            action("Tax Credit Memo Form")
            {
                ApplicationArea = all;
                Image = Print;
                // PromotedCategory = Report;
                // Promoted = true;
                trigger OnAction()
                var
                    SaleCrMemo: Record "Sales Cr.Memo Header";
                begin
                    SaleCrMemo.Reset();
                    SaleCrMemo.SetRange("No.", rec."No.");
                    if SaleCrMemo.FindFirst() then
                        Report.RunModal(Report::"Tax Credit Memo", true, true, SaleCrMemo);
                end;
            }
        }
        addafter("Category_Incoming Document")
        {
            group(Forms)
            {
                actionref(TaxCreditMemo_Promoted; "Tax Credit Memo Form")
                {

                }
            }
        }
    }
}
