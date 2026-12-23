report 50008 "Installation Report Order"
{
    Caption = 'Installation Report';
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = 'Report Layout/InstallationReport.rdl';

    dataset
    {
        dataitem(Header; "Service Header")
        {
            DataItemTableView = sorting("Document Type", "No.") where("Document Type" = const(Order));
            RequestFilterFields = "No.";

            column(DocNo; "No.") { }
            column(CompanyPicture; CompanyInfo.Picture) { }
            column(PrintWarrantyTerms; PrintTerms) { }
            column(CustomerName; Name) { }
            column(CustomerAddress; CustAddress) { }
            column(CustomerPONo; "Your Reference") { }
            column(InstallationDate; InstallDate) { }
            column(Warranty; WarrantyText) { }
            column(CustomerComment; "Customer's Comments") { }
            column(EngineerComment; "Engineer's Comments") { }
            column(EngineerName; EngineerName) { }

            dataitem(ItemLine; "Service Item Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.");

                column(ItemLineNo; "Line No.") { }
                column(Product; ProductName) { }
                column(Model; Description) { }
                column(SerialNo; "Serial No.") { }

                trigger OnAfterGetRecord()
                var
                    ItemGroup: Record "Service Item Group";
                begin
                    ProductName := "Service Item Group Code";
                    if ItemGroup.Get("Service Item Group Code") then
                        ProductName := ItemGroup.Description;
                end;
            }

            dataitem(ServLine; "Service Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Document Type", "Document No.", "Line No.") where(Type = const(Item), Quantity = filter(<> 0));

                column(MatLineNo; "Line No.") { }
                column(MatDescription; Description) { }
                column(PartNo; "No.") { }
                column(Qty; Quantity) { }
                column(ChargeType; Format(Header."Service Charge Type")) { }
            }

            trigger OnAfterGetRecord()
            var
                ServItemLine: Record "Service Item Line";
                Engineer: Record Resource;
            begin
                CustAddress := Address + ' ' + "Address 2" + ' ' + City + ' ' + "Post Code";

                InstallDate := "Posting Date";
                if "Call Completed" <> 0DT then
                    InstallDate := DT2Date("Call Completed");

                WarrantyText := '';
                ServItemLine.SetRange("Document Type", "Document Type");
                ServItemLine.SetRange("Document No.", "No.");
                ServItemLine.SetFilter("Warranty Starting Date (Parts)", '<>%1', 0D);
                if ServItemLine.FindFirst() then
                    WarrantyText := StrSubstNo('%1 to %2',
                        ServItemLine."Warranty Starting Date (Parts)", ServItemLine."Warranty Ending Date (Parts)");

                EngineerName := '';
                if Engineer.Get(Resource) then
                    EngineerName := Engineer.Name;
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(PrintTermsField; PrintTerms)
                    {
                        ApplicationArea = All;
                        Caption = 'Print Warranty Term';
                    }
                }
            }
        }
    }



    trigger OnPreReport()
    begin
        CompanyInfo.Get();
        CompanyInfo.CalcFields(Picture);
    end;

    var
        CompanyInfo: Record "Company Information";
        PrintTerms: Boolean;
        CustAddress: Text;
        WarrantyText: Text;
        EngineerName: Text;
        ProductName: Text;
        InstallDate: Date;
}
