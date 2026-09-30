import { NotificationProps } from '../../../typings';
import { debugData } from '../../../utils/debugData';

// Same four examples as the Figma "Notify stack".
export const debugCustomNotification = () => {
  const examples: NotificationProps[] = [
    { description: 'Kjøretøyets karosseri er reparert', type: 'inform', duration: 20000 },
    { description: 'Du kjøpte en Burger Shot-meny', type: 'success', duration: 20000 },
    { title: 'Lite drivstoff', description: 'Tanken er under 10 %.', type: 'warning', duration: 20000 },
    { description: 'Du har ikke nok penger', type: 'error', duration: 20000 },
  ];

  examples.forEach((data) => debugData<NotificationProps>([{ action: 'notify', data }]));
};
