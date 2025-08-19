#include "mainwindow.h"
#include <ui_mainwindow.h>
#include "cameracontrolshelp.h"


MainWindow::MainWindow(QWidget *parent) :
    QMainWindow(parent),
    ui(new Ui::MainWindow)
{
    ui->setupUi(this);
    ui->mygl->setFocus();

    connect(ui->redSlider, SIGNAL(valueChanged(int)), ui->mygl, SLOT(slot_setRed(int)));
    connect(ui->greenSlider, SIGNAL(valueChanged(int)), ui->mygl, SLOT(slot_setGreen(int)));
    connect(ui->blueSlider, SIGNAL(valueChanged(int)), ui->mygl, SLOT(slot_setBlue(int)));

    connect(ui->metallicSlider, SIGNAL(valueChanged(int)), ui->mygl, SLOT(slot_setMetallic(int)));
    connect(ui->roughnessSlider, SIGNAL(valueChanged(int)), ui->mygl, SLOT(slot_setRoughness(int)));
    connect(ui->aoSlider, SIGNAL(valueChanged(int)), ui->mygl, SLOT(slot_setAO(int)));

    // Create and set up the button group for material selection
    materialButtonGroup = new QButtonGroup(this);
    materialButtonGroup->addButton(ui->defaultMaterialRadio);
    materialButtonGroup->addButton(ui->marbleRadio);
    materialButtonGroup->addButton(ui->woodRadio);
    materialButtonGroup->setExclusive(true);

    // Connect material selection radio buttons
    connect(ui->defaultMaterialRadio, &QRadioButton::toggled, [this](bool checked) {
        if (checked) {
            ui->mygl->slot_setUseProceduralMaterials(false);
        }
    });
    connect(ui->marbleRadio, &QRadioButton::toggled, [this](bool checked) {
        if (checked) {
            ui->mygl->slot_setUseProceduralMaterials(true);
            ui->mygl->slot_setUseMarble(true);
            ui->mygl->slot_setUseWood(false);
        }
    });
    connect(ui->woodRadio, &QRadioButton::toggled, [this](bool checked) {
        if (checked) {
            ui->mygl->slot_setUseProceduralMaterials(true);
            ui->mygl->slot_setUseMarble(false);
            ui->mygl->slot_setUseWood(true);
        }
    });
}

MainWindow::~MainWindow()
{
    delete ui;
}

void MainWindow::on_actionQuit_triggered()
{
    QApplication::exit();
}

void MainWindow::on_actionCamera_Controls_triggered()
{
    CameraControlsHelp* c = new CameraControlsHelp();
    c->show();
}
