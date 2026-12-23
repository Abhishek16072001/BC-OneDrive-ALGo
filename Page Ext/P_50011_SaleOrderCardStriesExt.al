pageextension 50011 SaleOrderCardStriesExt extends "Sales Order"
{
    layout
    {
        // modify("Salesperson Code")
        // {
        //     trigger OnAfterValidate()
        //     var
        //         Salesperson: Record "Salesperson/Purchaser";
        //     begin
        //         if Salesperson.Get(rec."Salesperson Code") then begin
        //             rec."NSM Code" := Salesperson."NSM Code";
        //             rec."RSM Code" := Salesperson."RSM Code";
        //             rec."Zone Code" := Salesperson."Zone Code";
        //             rec."Region Code" := Salesperson."Region Code";
        //             rec."Territory Code" := Salesperson."Territory Code";
        //             rec.Modify();
        //         end else begin
        //             rec."NSM Code" := '';
        //             rec."RSM Code" := '';
        //             rec."Zone Code" := '';
        //             rec."Region Code" := '';
        //             rec."Territory Code" := '';
        //             rec.Modify();
        //         end;
        //     end;
        // } //tyagi Write on Table 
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
            field("Customer Type"; Rec."Customer Type")
            {
                ApplicationArea = all;
            }
        }
    }
    actions
    {
        addafter("O&rder")
        {
            action("Sale Order Acknowledement Form")
            {
                ApplicationArea = all;
                // PromotedCategory = Report;
                // Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    Saleheader: Record "Sales Header";
                begin

                    Saleheader.SetRange("No.", Rec."No.");
                    if Saleheader.FindFirst() then begin
                        Report.Run(Report::"Sales Order Acknowledgement", true, true, Saleheader);
                    end;
                end;
            }
            action("Proforma Invoice Form")
            {
                ApplicationArea = all;
                // PromotedCategory = Report;
                // Promoted = true;
                Image = Print;
                trigger OnAction()
                var
                    Saleheader: Record "Sales Header";
                begin

                    Saleheader.SetRange("No.", Rec."No.");
                    if Saleheader.FindFirst() then begin
                        Report.Run(Report::"STERIS Proforma Invoice", true, true, Saleheader);
                    end;
                end;
            }
        }
        addafter(Category_Category8)
        {
            group(Forms)
            {
                actionref(SaleOrderAcknowledementForm_promoted; "Sale Order Acknowledement Form")
                {

                }
                actionref(ProformaInvoiceForm_Promoted; "Proforma Invoice Form")
                {

                }
            }
        }
    }
}
