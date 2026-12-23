pageextension 50012 SaleShipmentCardExt extends "Posted Sales Shipment"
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
        addafter(CertificateOfSupplyDetails)
        {
            action("Delivery Challan Form")
            {
                ApplicationArea = all;
                Image = Print;
                // PromotedCategory = Report;
                // Promoted = true;
                trigger OnAction()
                var
                    SaleShipmentHeader: Record "Sales Shipment Header";
                begin
                    SaleShipmentHeader.Reset();
                    SaleShipmentHeader.SetRange("No.", rec."No.");
                    if SaleShipmentHeader.FindFirst() then
                        Report.RunModal(Report::"Delivery Challan Report", true, true, SaleShipmentHeader);
                end;
            }
        }
        addafter("Category_Certificate of Supply")
        {
            group(Forms)
            {
                actionref(DeliveryChallanform_Promoted; "Delivery Challan Form")
                {

                }
            }
        }
    }
}

