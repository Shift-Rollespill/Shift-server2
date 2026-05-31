const config = {
    idCardSettings: {
        closeKey: 'Backspace',
        autoClose: {
            status: false,
            time: 3000
        }
    },
    licenses: {
        'id_card': {
            header: 'ID-KORT ID-DUODASTUS',
            background: '#d7eef0',
            prop: ''
        },
        'driver_license': {
            header: 'FORERKORT FORARKORT',
            background: '#efd5dc',
            prop: ''
        },
        'temporary_driver_permit': {
            header: 'Midlertidig forerbevis',
            background: '#f3f3f3',
            prop: ''
        },
        'weaponlicense': {
            header: 'Weapon License',
            background: '#c7ffe5',
            backgroundImage: 'https://i.ibb.co/vxvGzg1/card.png',
            prop: 'prop_franklin_dl',
        },
        'lawyerpass': {
            header: 'Lawyer Pass',
            background: '#f9c491',
            backgroundImage: 'https://i.ibb.co/vxvGzg1/card.png',
            prop: 'prop_cs_r_business_card'
        }
    }
};

export default config;
