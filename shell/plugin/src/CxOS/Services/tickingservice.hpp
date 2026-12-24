// Modificado para o Cx OS em 2026-12-24 (base: Caelestia shell v2.6.0, GPL-3.0-only).
#pragma once

#include <qtimer.h>

#include "service.hpp"

namespace cxos::shell::services {

class TickingService : public Service {
    Q_OBJECT

    Q_PROPERTY(int updateInterval READ updateInterval NOTIFY updateIntervalChanged)

public:
    explicit TickingService(QObject* parent = nullptr);

    [[nodiscard]] int updateInterval() const;

signals:
    void updateIntervalChanged();

protected:
    virtual void tick() = 0;

private:
    void start() final;
    void stop() final;

    void applyInterval(int ms);

    QTimer* m_timer;
    int m_interval = 1000;
    bool m_running = false;
};

} // namespace cxos::shell::services
